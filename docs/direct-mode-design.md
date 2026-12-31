# Direct mode: design of the foundations (stage D1)

The accepted plan is `docs/v3/direct-mode-plan.md` in mc-webui; the hardware
facts come from the D0 trial (Galaxy S20 FE, Heltec V4, Xiao nRF52840, firmware
1.19.0). This file says how it is built and why. Since D3, part 6, it is in both
flavours and always on; before that a hidden switch in the dev flavour.

```
 UI isolate                              service isolate
 ----------                              ---------------
 screens -> MeshBackend                  McTaskHandler
              |- RemoteBackend            |- ServerLink  (one per server)
              '- DirectBackend            '- RadioLink   (one connected radio)
                   |   |                        '- RadioEngine
                   |   '--- EnginePort (messages) ---'  |  '- RadioClient (mc_protocol)
                   |                                    |        '- RadioTransport (BLE/USB/TCP)
                   '------------ RadioDb (one SQLite file, two connections)
```

## 1. How the UI talks to the engine

**The database is the main channel, messages are only hints and commands.**

- One SQLite file per radio, WAL mode, opened by both isolates, each with its
  own connection and a busy timeout. History therefore opens with no service
  and no radio.
- Who writes what:
  | Writer | Rows |
  |---|---|
  | Engine | messages, copies, contacts, channels, delivery and retry state, `meta` |
  | UI | drafts, read markers, new rows in the outbox, the user's marks and settings (how a channel notifies too), saved paths, the list of regions (naming it on stored messages) |
  | Both | state of an outbox row, only by a conditional update (`WHERE state = ...`) |
- **Sending** is an outbox row plus a `kick`. If the kick is lost (service
  starting, app killed) the row is still there and the engine takes it at its
  next session. The engine marks a row `taken` before the radio sees the
  command; the radio's answer turns it into a message in one transaction. A row
  found `taken` at a start was given to the radio without an answer: it becomes
  `unknown` and is never sent again by itself. A row that waited over 2 minutes
  is `stalled` and waits for the user, as with a server.
- **Change notices** go from the engine to the UI as a set of table names,
  gathered over 50 ms. The UI hands them to drift, whose streams query again.
  A notice can be lost while the UI is away, so after every attach and every
  return to the foreground the UI marks all tables as changed.
- **Commands** are maps `{call, id, device, method, args}` with a reply
  `{id, ok | error}`, over the existing `sendDataToTask` / `sendDataToMain`
  channel. Every call has a timeout in the UI. The service starts with a `hello`
  carrying a new epoch: calls open from an older epoch fail at once, as "may
  have been done" when the call is a write. The UI never repeats a write itself.
- **Attach and detach** need no handshake. The UI asks for a status when it
  attaches and gets the last one; the engine never waits for the UI.

`EnginePort` is an interface with two forms: the service channel, and a pair in
memory. The tests run the real `DirectBackend` and the real engine with two
connections to one file, so attach, detach and lost notices are tested.

Rejected:
- *drift's shared isolate server.* The two Flutter engines are separate isolate
  groups, and the server would live in the service, so history could not be
  opened without it.
- *Only the engine reads and writes, the UI asks by message.* Every screen would
  need its own message type, and nothing would work without the service.

**Migrations.** After an update the service can start at boot at the same moment
as the UI, and both would migrate. File locks do not help, as they belong to the
process and both isolates are in one. So the migration runs in drift's `setup`
callback as plain SQL inside `BEGIN IMMEDIATE`: the second connection waits, then
finds the new version. drift itself never migrates this file. The switch to WAL and
the start of that transaction need their own retry, because SQLite does not always
apply the busy timeout to them. A test compares
the schema built by the SQL steps with the one drift expects.

## 2. Time-critical work while the phone sleeps

Measured in D0: a 5-minute Dart timer ran every 25-32 minutes, a 60 s one up to
472 s late. This is the CPU being suspended, which starts soon after the
screen goes off, not only deep Doze. Received BLE frames did wake the app on time.

**Rule: a deadline is a stored wall-clock time, never just a timer.** The engine
keeps a `DeadlineQueue`. Whatever wakes the process runs what is due:

| Layer | Wakes when | Good for | Limit |
|---|---|---|---|
| a. Every received frame | mesh traffic (about 8 packets a minute in D0) | everything, for free | a quiet mesh, a link that is down |
| b. Dart timer | CPU awake | screen on, charging | stops in suspend |
| c. Timed partial wake lock | held from the start of a send until its answer, at most 75 s per attempt and 5 min per message (a flood waits 60 s) | the usual case: send, then lock the phone | ignored in Doze without the battery exemption |
| d. Exact alarm while idle | one alarm, 3 s after the earliest deadline worth it | long waits, a quiet mesh, a lock that was refused | needs the battery exemption; without it the alarm is inexact and may be many minutes late |
| e. The service's 60 s event | CPU awake | last resort | late in Doze like (b) |

- No permanent wake lock: it got the service killed on Samsung (stage 4.1).
- (c) is acquired with a timeout in the platform call, so a crash cannot leave it
  held (`packages/mc_wake`; `WakePlan` works out until when). It needs
  `WAKE_LOCK`, which the app declares for this alone.
- For (d) Android's documentation exempts apps on the battery allowlist from the
  exact-alarm permission; the app already asks for that exemption. We do not
  request `USE_EXACT_ALARM`, which Play keeps for clocks and calendars.
- Late must be harmless. A retry that runs late is still sent with the same
  timestamp, so the receiver recognises a repeat; an acknowledgement that comes
  after "failed" turns the message to "delivered". A retry older than 10 minutes
  is not sent any more: the message is marked failed.
- Keep-alives: BLE and USB need none. TCP uses the radio's traffic; MQTT (D4)
  takes a keep-alive of 15 min or more, since published packets count as one.
- What stays impossible: exact retries in deep Doze on a silent mesh without the
  exemption. The app must not promise it.

- The alarm (`McWake.alarm`) is set for every such deadline and taken back when the
  work is done in time, so it rings only when (a) to (c) have failed. The steps of a
  direct message and the echo checks ask for it; what only marks a message as failed,
  or waits for a radio that is away, does not wake the phone.
- Its receiver lives in the process, not in the manifest: without the engine there is
  nothing to wake. It holds a lock of its own for 15 s, until the step asks for (c).

D1 built the queue with (a), (b) and (e), D2 added (c) with its simple retry, D3 (d)
with the full retry. The alarm is not measured on a sleeping phone yet.

## 3. When the service runs

```
wanted = (notifications on and an active server) or (a device set to connected)
```

- "Connected" is the user's choice, stored in the profile. It survives a restart
  of the app and the phone. At most one device has it.
- With notifications off and a radio connected, the service runs for the radio
  only: **server links are opened only while notifications are on**, as today.
  Alerts of the radio follow the same switch.
- Types: `remoteMessaging` for servers, `connectedDevice` for a radio, both for
  both. Android fixes them when the service starts and the plugin cannot change
  them later, so a type that is missing stops and starts the service. Server links
  then reconnect and catch up from their cursor. A type too many stays: Android refuses a
  start from the background, and the radio would be lost for a server that is gone. The UI
  looks for a missing service each time it comes to the front.
- `connectedDevice` is asked for only with a radio, so a phone with servers alone
  runs the service as before. On Android 14+ it also needs a Bluetooth grant or
  `CHANGE_NETWORK_STATE` before the start; the manifest has the latter.
- One permanent notification for everything, as now.

## 4. Sessions, capabilities, alerts

- `MeshSession` (UI) and `ServiceLink` (service) are what a server and a device
  have in common. `ServerSession` and `ServerLink` keep their code; the registry
  and the task handler know only the interfaces. An id is a server's UUID or a
  radio's public key (64 hex); neither can be mistaken for the other.
- `MeshBackend.capabilities` is synchronous and has three answers per item:
  *yes*, *no* and *not known yet*. The strings of `GET /server` stay inside
  `RemoteBackend`.
- `ActionFailed.notSupported` (this connection can never do it) and
  `ActionFailed.notReachable` (the radio or server is away now) are told apart.
- `MessageAlert` replaces the generated `NotifyFrame` from the inbox outwards.

## 5. The protocol package

- **Replies carry no number**, so one command runs at a time and each has a
  timeout. After a timeout a late `OK` could be taken for the answer of the next
  command. So a timeout is followed by a *barrier*: `GET_DEVICE_TIME`, whose
  reply has a code nothing else uses. Until it arrives, generic replies are
  dropped. Three failed barriers reset the link.
- **A message frame is never dropped**, also when nobody waits for it: the radio
  has already removed it from its queue.
- **Contacts stream beside other commands.** The firmware answers commands while
  it lists contacts, and a full list takes 21 s over BLE. The list therefore
  frees the command slot after its first reply. Only `GET_CONTACT_BY_KEY`, which
  uses the same reply code, waits.
- **Cut frames** (ESP32, over MTU - 3 bytes): read the characteristic back, use
  it only if its beginning is the same, else deliver the frame marked as cut.
  Later notifications wait, so the order stays.
- Frames of unknown codes are reported by code and length and never fail
  anything. The device info frame has no public raw form (it holds the PIN).

## 6. Session order and what is stored

1. `APP_START`, repeated while the link is being encrypted; the public key must
   be the profile's, otherwise the link is closed (`wrong_radio`).
2. `DEVICE_QUERY`: switches the radio to the new message format.
3. Channels, then the message queue, then contacts. D0 said messages first; the
   channel list is the exception, because a queued message names its channel by
   slot only, and a wrong slot would store it in the wrong conversation. It
   costs up to 3 s against 21 s for contacts.
4. Contacts: a full read when there was none, after 24 h, or when the radio's
   clock went back; else only the changes. A contact missing from a full read is
   confirmed one by one with `GET_CONTACT_BY_KEY` before it is taken as deleted.

A message is stored, in a transaction, before the next is asked for.

- **Dedup key:** conversation, sender (DM), sender's timestamp, text type and the
  first 100 bytes of the text. It covers repeats of a DM (the sender keeps the
  timestamp), the echo of an own channel message, and a cut copy next to a whole
  one, whose longer text then wins.
- **Own timestamps** grow by at least 1 s per conversation: two equal channel
  messages in one second would be one packet on air, and lost.
- **Time shown:** receipt time for live messages. The radio does not say when a
  queued one came, so it gets the sender's time, kept between the last moment
  the queue was empty and now.
- **Unread** counts by the local id, not by time.
- **An open chat** reads its newest 300 messages, or all unread ones, at every change, and more
  when the user goes back. Nothing is deleted by age yet: `copies` and packets of old messages
  grow by the traffic of the user's channels.
- A DM from an unknown key is stored under `d:<12 hex>` as the server does, and
  moves to `d:<public key>` when the contact appears.
- An alert for a direct message from a key not known yet waits until the
  contacts are read, so it can name the sender.
- Channel keys go to secure storage, never into the database or a log.
- Search has its own index over `messages.n` (section 13); retention has an index on
  time.

## 7. Why there is no link (D2)

A transport says why it cannot connect (`TransportStuck` with a `LinkTrouble`),
the engine keeps the last reason until the link is up, and both the start screen
(through the service's link states) and the radio's chats show it in words.

| Trouble | Found by | Goes on by itself |
|---|---|---|
| Bluetooth off | adapter state | when it is switched on |
| no permission | the connection fails and the permission is missing | yes, with pauses |
| not found | no link for 60 s, at the start or after a loss; also when another phone has the radio, which then does not advertise | yes, inside Android |
| not found, unpaired radio | a search of 30 s did not see it; then a link by the address alone is tried for 60 s, and so on in turns | with pauses, by timers: late while the phone sleeps |
| in use, BLE | Android lists the radio as connected although we are not: another app would share our link, and each would take messages from the other | checks again; joins only when the user says so |
| in use, Wi-Fi | the radio closed the link within 30 s, three times in a row: a second client keeps taking it over | yes, giving way more and more (up to 60 s) |
| pairing | the bond failed or was removed | **no**: every try would ask for the PIN again |
| USB missing, USB refused | device list, Android's answer | when the cable is plugged in; Android's question is never repeated without the user |

- **A fresh pairing is waited for** (7 s at most) before its link is closed: Android 16
  throws a pairing away that it has not finished. An unpaired radio is searched for
  first: Android takes an unknown address for a public one, and an nRF52's is random.
- The UI's own link while a radio is added is seen as "another app" for a moment,
  so "in use" is said only after three checks.
- Adding a radio needs the phone free of other radios: the connected one is let
  go first, and taken back when nothing was added. That it must come back is
  stored in the config (`pausedDevice`), as the app may be killed meanwhile.
- "Let go" is what the service says (`released`), after the engine has stopped and
  the database is closed, and in the order of its reloads; never a guess by time.
  Removing a radio deletes its files only then.
- What a radio cannot do is a fixed list (`DirectBackend.capabilitiesOfRadio`),
  so screens know it before the backend is open (`capabilitiesNow`, `mayDo`). For
  a server these helpers never hide anything.

## 8. Contacts, channels and retries (D2)

- **Changes run one at a time** (`radio_edits.dart`) and are read back from the
  radio before the database believes them. A lost answer is therefore no failure
  where the result can be read.
- **The app's own marks** (block, ignore, protect, keep path, mute, favourite
  channel, retry settings) are written by the UI side and need no radio. The
  engine never writes those columns.
- **Blocked senders** are hidden by the queries, not deleted: unblocking brings
  their messages back.
- **New nodes.** With manual approval off the firmware adds every node and its
  type bits do nothing; with it on the bits let types through. The app shows what
  the radio does. `NEW_ADVERT` means "heard but not added": such a node waits for
  approval, or is ignored by itself. An approved one goes on the radio or stays a
  contact of the phone only, which needs no radio. A radio just added is asked about
  once it is linked (`new_nodes.dart`): the phone only (preselected), approval, or the
  radio. A companion decrypts direct messages only with the keys of its own contacts
  (`searchPeersByHash` in the firmware) and drops others in silence, so somebody who is
  not on the radio cannot write first; the texts say so.
- **Channels** are written to a free slot only after the queue was emptied (a
  queued message names its channel by slot) and after the slot was read again
  (another app may have used it). Slot 0 is left to the Public channel, which is
  recognised by its key.
- **Retries** follow mc-webui: section 12. Every try has its own code and any of
  them counts, also after "failed" or a cancel.

## 9. The radio's own settings and its clock (D2)

- **A setting is judged by what the radio reports afterwards**
  (`radio_settings.dart`), field by field. Radio parameters go last, so that a
  wrong value leaves the rest done.
- Asking for the settings (`APP_START`) ends a listing of contacts under way, so it
  waits for the listing and holds the next one off.
- **One command sets several things.** "Other parameters" holds manual approval,
  telemetry, position in adverts and extra ACKs: read first, written back whole.
  `SET_RADIO_PARAMS` switches client repeat off when it is not said, so its state is
  asked for first and sent along.
- **The clock goes forward only**, as in the firmware. It is set from the phone's
  when it is over 30 s behind, after the contacts of a session were read and then
  every hour. Not before: a radio that restarted in the past stamps changes with old
  times, and only its slow clock tells that a full listing is needed. A phone whose
  own clock is before 2026 never sets it. One that is ahead cannot be put right, not
  even by a reboot: the firmware then starts from the newest change of a contact. So
  a phone set ahead by mistake spoils the radio's clock; accepted, as mc-webui does it.
- **A reboot** is never answered. The message queue is emptied first, as the radio
  forgets it.
- **The Bluetooth PIN** is never read, stored or logged; the app keeps only whether one
  is set. It counts from the radio's next start.
- **Notifications** of a chat go when it is read from the list, muted, blocked or
  deleted (`onQuiet`), not only when it is opened.

## 10. Copies and routes (D3)

- **Every packet heard comes in the RX log**, before the message it carries is
  read from the queue, and again for each repeat. Reports wait in memory
  (`heard_packets.dart`, 10 minutes, 400 packets) until their message is stored;
  after that a copy finds it in the database, also after a restart.
- **Filing runs in the engine's one chain**, once for every copy heard and once
  for every message stored. Whichever comes last finds the other, so there is no
  order in which a copy is lost or stored twice.
- **Channel messages** are found by the packet hash, which follows from the
  channel key and the text. The echo of an own message is found the same way.
- **Direct messages** are encrypted for the two sides and only the radio has the
  secret. The first copy is told by sender, way and SNR within 30 s, as mc-webui
  does it; its hash then finds the others. Nothing is guessed after a lost link,
  nor for messages that waited in the radio. Of two that fit the older one is
  taken, as the queue keeps the order.
- **Left out early:** cut reports, those that come before the radio is known to be
  the right one, and channels this radio does not have.
- **The first copy is kept whole** (`raw_packet`), so the region of a message can
  still be named when the region is added later.
- **"Nobody heard it" is said only when it can be known.** Packets over 173 bytes
  are never reported, and those that came while the phone was away have no report:
  the details and the map say which (`NoCopies`). For an own message its echo
  state knows (section 11).

## 11. Regions and the resend in channels (D3)

- **A region set on the radio is sticky** and counts for every flood it sends, also
  direct messages and its own answers. So it is set, the message sent and the region
  taken back under one lock (`_transmit`), which every message goes through. When it
  could not be set, the message is not sent; when it could not be taken back, the
  next send does that first.
- **The radio's default region belongs to the radio.** It is read at every session
  (mc-webui cannot read it and trusts its own list). One set by another app joins the
  list, unless its key does not follow from its name: such a one is only shown as the default.
- **The list of regions** is the app's own and needs no radio. A packet carries a code
  of two bytes, never a name, so a message is named after a region of the list, also
  when that is added later: the first copy heard is kept whole.
- **An own channel message is kept as the packet that went out**, so the very same one
  can be sent again. Who has it already ignores it.
- **Echo checks** (`echo_checks.dart`) follow mc-webui: 15 s, a delay (10 s, a
  setting), one resend, 15 s more, then "not heard". They are deadlines, and the
  processor is kept awake for them.
- **"Not heard" is a claim**, so before each step the radio is asked for its time: the
  answer comes after everything it heard, and proves that the link lives. A link lost
  meanwhile, a restart of the service or a packet too long for the RX log give
  "unknown", and nothing is sent by itself. A copy heard later still makes it "heard".
- **No automatic resend 4 minutes after the send** (the phone slept): repeaters forget a
  packet, and it would arrive as a new message. By hand the app asks first.

## 12. Several paths and the full retry (D3)

- **The plan is made at the first send** and stored with the delivery (`legs`,
  `flood_from`), so a restart or a change of the settings does not mix it up:
  | Path on the radio | Saved paths | Tries |
  |---|---|---|
  | no | none | flood |
  | no | some | flood, then each saved one |
  | yes | none | the path, then flood |
  | yes | some | the path, each other saved one, then flood |

  The primary saved path goes first; "keep path" leaves out the flood at the end.
- **The path belongs to the contact, not to the message**, so several messages to one
  contact can take it from each other. Each try by a saved path therefore looks at the
  radio first. Tries "by the path" take what is there.
- **The primary path goes back** after the last try, a delivery or a cancel, as on the
  server: also after a flood that found a new path. A mark on the contact
  (`path_tried`), set before the path is changed, keeps this over a lost link and a
  restart. It waits while another message is still on a path of its own.
- **A path the user sets meanwhile stays**: it takes the mark away, and messages under
  way go on by this path only. mc-webui puts the primary one back all the same.
- With every saved path deleted meanwhile the contact is left without a path, not on one
  of the deleted.
- Changes of a path run in line with the user's own changes (`_edit`), as a contact is
  written whole; putting back runs in line with the tries, never between the path of
  a try and its send.

## 13. Search, notification profiles, analyzers (D3)

- **The search index** is an FTS5 table kept by triggers in the database, so no write
  can forget it and drift need not know it. It reads the text through a view that turns
  ł into l: the index folds other accents by itself, but not this one (nor does the
  server's). The rules are the server's: every word must be there, the last one may be
  the start of a word, nothing is an operator.
- Results go by the order of storing, walked backwards, so a common word costs no more
  than a rare one. Only what this phone has stored is searched.
- **Profiles and analyzers belong to the phone**, not to a radio: `library.json` beside
  `config.json`, written by the UI only. The service reads it again for each message of a
  channel with a profile, so no notice of a change can be lost. A channel keeps only the
  id of its profile, in the radio's database, or `*` for any of the profiles there are,
  also ones made later (B16; a server does the same from revision 15, feature `notify_any_profile`).
- **The rules** (`notify_rules.dart`) are a port of mc-webui's `notify_rules.py`; with a
  server the server still decides. The engine holds back the alert, the chats list counts
  the unread messages that pass. Direct messages have no profile, as on the server.
- **When in doubt it alerts**: a profile that was deleted, a file that cannot be read, or
  a message that came cut holds nothing back. Ids of profiles are random and never come back, as a radio that is
  not open may still name a deleted one.
- A phone starts with the analyzer a new server starts with. It is opened only when the
  user taps it.

## 14. Settings from a server (D3)

- **Each kind is chosen on its own**: analyzers, notification profiles, regions and MQTT
  brokers (section 15) are
  the user's own or a copy of a paired server's. One way, and the server wins: a linked
  list is only read on the phone, and the library itself refuses a change.
- **The copy is refreshed** (`library_sync.dart`) by the UI when the app starts or comes
  back, at most every ten minutes, and when the user asks. It uses a `RemoteBackend` that
  is never started: a few reads, no socket, no sync, no database.
- The last copy stays when the server cannot be reached, when the user takes the list
  back, and when the server is removed from the app. An answer that comes after the user
  has switched is dropped.
- **Regions are only added** to each radio's own list, which stays the one that counts:
  channels and stored messages name regions, and a radio's default is its own. So this
  kind is not read-only, and a region gone from the server stays.
- **A region is deleted by the user only**, from the radio's list, and not while a channel
  of the radio sends into it, while it is the radio's default, or while it would come back
  from a server. It leaves the last copy of a server's list too. Stored messages keep the
  name.
- The first three lists stand together on the Radio tab, with or without a server; one that comes
  from a server has a button that makes it the user's own.
- **"Copy to this radio"** (`copy_to_radio.dart`) is done once: channels with keys and
  regions (the server gives keys to owners only), contacts with saved paths. It adds and
  never removes; a contact that is there gets only the paths, and the user's own primary
  path stays. One thing at a time, each with its own result; it ends when the radio or
  the server is gone.
- **"Contacts of a server to the phone"** (`take_contacts_page.dart`) keeps all contacts of
  the chosen types in the radio's database, not on the radio: names, types, positions and
  times, no paths. Ignored ones of the server come too, as ordinary contacts; blocked and
  waiting ones do not. One that is there keeps its place and marks and only takes what a
  later advert says. No link to the radio is needed.

## 15. The mobile observer (D4, planned)

The phone publishes every packet its radio hears to MQTT brokers, as the observer of
mc-webui does (`app/observer.py`, `app/observer_auth.py`): same topics, same JSON, same
presets, same token. An analyzer must not see a difference. **Parts 1 to 4 are
written** (`observer.dart` and `RadioClient.sign` in `mc_protocol`; `lib/features/direct/
observer/`, owned by the engine; the screen of server mode). Left: part 5.

**What goes out.** `meshcore/<IATA>/<KEY>/packets` for each packet, not retained, and
`.../status` (online, offline, and a last will), retained; QoS 0. The JSON keeps the
quirks of meshcore-packet-capture: all values are strings, and a packet that cannot be
decoded still goes out with route "U" and type "0", and `payload_len` is the length of the
whole packet (that is what `meshcore_py` reports). So it is made from the raw bytes of
the RX log, before `MeshPacket.parse` drops anything. A frame cut on its way over BLE is
not published: its hash would be wrong. Packets over 173 bytes are never reported by the
radio, so they are missing, and the screen says so.

**Where it runs.** In the engine, in the service's isolate, so it lives with the link to
the radio and needs no screen. The path of a packet stays free of waiting: format it,
hand it to each connected broker, count it. No broker, or a slow one, may delay messages.

**Logging in.** The radio signs a token (commands 33 to 35: start, data, finish) that is
valid for 24 hours, one per broker address. The three commands are one unit in the command
queue: another command's error in between ends the signing (seen on the server). The token
is kept in memory and made anew 5 minutes before its end, and at most every 10 minutes
after a refused login. Signing that failed is tried again after 5 minutes (the server tries
three times at once; there other commands could break in, here they cannot). While the radio is away nothing can be signed, but nothing is heard
either. The server checks the signature itself, the app does not: no library we have
does Ed25519, and a wrong signature ends as a refused login, which is shown and tried again.

**MQTT.** Only connect with a last will, publish at QoS 0, ping and disconnect are needed,
over TLS and over a WebSocket. The client is a small one of our own (`mqtt.dart`), because
the keep-alive and reconnect of a package would run on bare timers, which stop while the
phone sleeps (section 2). Ours use the `DeadlineQueue`. A ping goes out every 15 minutes,
also when packets do: at QoS 0 its answer is the only sign that the broker is still there.
No alarm wakes the phone for a broker. After a lost connection: 1 s, doubled up to 2
minutes, and at once when the network comes back; only a connection that lasted a minute
starts the count again. What is heard meanwhile is not kept for later, as on the server. A
slow broker has 64 KB waiting at most; what comes on top is dropped and counted. Dart
cannot close a socket that hangs while TLS is agreed on, so only five of those are begun in
half an hour. Known and left, as on the server: when a renewal's new connection fails and
the observer is then switched off, the broker keeps the old "online".

**When it is on.** Off by default, per radio, with a location code (IATA) per radio: a
phone travels, a server does not. It connects when the radio is ready. When the radio stays
away for a minute it says "offline" and closes. The client id differs from the server's, or
the two would throw each other out when a radio moves from the server to the phone.

**Settings.** Brokers join analyzers, profiles and regions in the library (section 14): the
user's own, or a copy of a server's. The switch, the location code, and which brokers are
on belong to each radio (its database), so a broker of a server's list can be left out.
Passwords go to secure storage, under a hash of the address, the user name and the TLS
settings: a server never gives one out, so it is typed once, and a list that sends the
broker elsewhere, or to no encryption, does not take the password along. The presets are
copied from `observer_auth.py` (`observer_config.dart`): change both together. The engine
reads all of it at the start of every session, when the UI says that it changed, and every
ten minutes, as a refreshed list may find no screen of the radio open. A broker switched
off stays off when it moves. A password is taken only for the broker the user saw. The
screen is the one of server mode, behind `Cap.observer`; it asks the engine for its state
every few seconds.

**Scheduled flood adverts** exist as on the server: off by default, only while the observer
is on, the first soon after they are switched on. The time of the last one is stored, and a
flood advert sent by hand counts too. A deadline that wakes nobody: late is harmless.

**What the user must know,** behind the (i) of the switch: the packets and the radio's name
and key become public, and the repeaters heard on the way tell roughly where the phone was.
Mobile data: about 12,000 packets a day at the 8 a minute seen in D0, some 700 bytes each,
so an estimated 8 MB a day for each broker. Measured on a walk of 64 minutes (2026-12-27,
8 packets a minute, one broker): 0.42 MB, or 9.4 MB a day. A switch, off by default, keeps
it to Wi-Fi: on another network the connections are closed.

**Parts**
1. Signing in `mc_protocol` and the simulated radio; the token and the packet JSON, tested
   with vectors made by the server's Python code.
2. The MQTT client and the observer in the engine, tested against a broker in memory:
   lost network, refused login, renewal, a radio that goes away.
3. Settings, brokers in the library and from a server, the screen, counters and states.
4. Adverts, Wi-Fi only, texts, independent review.
5. Trial: packets on a public analyzer during a walk with the screen off; data and battery.

## 16. Full parity (D5, under way)

**Part 1 is done** (`mesh_questions.dart`, started calls in `engine_port.dart`), tried on air 2026-12-27.
**Part 3 is done** (`repeaters.dart`), tried on air 2026-12-27 zero hops away: the console as an
admin, the rest as a guest.
**Part 4 is done** (`repeater_changes.dart`), tried on air 2026-12-28 zero hops away: settings,
regions and a zero-hop advert; not the password, radio, reboot, power off and neighbours.
**Part 5 is done** (`own_radio.dart`), tried on a Heltec V4 over Bluetooth 2026-12-28: packets, console,
Wi-Fi written, the key shown, changed and brought back, factory reset ("probably wiped", as the
radio forgets its pairings too).
**Part 2 is done** (`rooms.dart`, database step 7), tried on air 2026-12-27 but for a radio restart and alerts.

Rooms, repeaters, trace, ping, discovery, telemetry of contacts, functions of the user's
own radio, a live RX log. **The screens of server mode exist for all but the last two**
(`features/rooms`, `features/radio`), so the work is below them: the members of
`UnsupportedBackend` move to `DirectBackend`, each with its `Cap`. Rules are ported from
mc-webui (`app/services/{probes,repeaters,repeater_admin,rooms}.py`,
`app/domain/{repeater_cli,rooms}.py`) with their tests as vectors; change both together.
Facts below were read in firmware 1.19 (`companion_radio`, `simple_repeater`,
`simple_room_server`), not tried on air.

**One question to the mesh at a time.** The radio remembers one open request (login,
status, telemetry, binary, anonymous); the next one wipes it, and its answer is then lost
or comes unasked. So all of them go through one slot in the engine (`mesh_questions.dart`),
held from the send to the answer or the timeout. Trace and discovery have a tag of their
own and need no slot. What may flood goes through `_transmit`, or it would leave in the
region of a channel message sent at that moment (section 11). Messages do not wait for the
slot. A question that waited a minute for its turn is not sent ("busy").
- Binary answers are matched by the tag of `RESP_CODE_SENT`; logins and status by the key.
- A console answer has no number at all: it is a text (`cliData`) from the node, matched
  by its sender only. After a line without an answer the next one to that node is
  refused for 30 s, or until the late answer came, which is dropped. Firmware repeats a
  prefix `XX|` in its answer, which would tell them apart, but before 1.19 a long answer
  then runs over its buffer (fixed in 22465869): not used.
- **A `cliData` text is never stored or alerted**: an answer can hold a password. It goes
  to the console that waits, or is dropped, also when it was in the radio's queue before
  the link came up.
- Waiting: the radio's estimate, at least 15 s (console 10 s), as on the server. Nothing
  is repeated by itself. No alarm; the timed wake lock covers an open question.

**Long operations.** `EngineClient.call` gives up after 60 s and has no steps. An
operation gets an id: started by a call, then `progress`, `result` and `cancel` messages,
wrapped as the `MeshOp` the screens know. It belongs to the engine: closing the screen
does not break a batch of settings in the middle. A lost link, a restart of the service or
a cancel ends it, and what was sent without an answer is reported as "may have been done".

**Logins.** A wrong password and a node out of reach look the same (silence); the text
says so. Passwords go to secure storage per radio and node (15 bytes at most count), never
into the database, a log or an error. A session (role, time) is kept in the database, as
the node remembers it too; after a restart of the radio it is marked "stale", not ended
(a lost link of the phone changes nothing between the radio and the node). Which
password a late answer belongs to is unsure for two minutes, so it is not saved then. A
new admin password is saved only when the node confirmed it.

**Rooms.**
- The radio itself confirms posts to the room, also with the phone away; they wait in its
  queue. The room stops pushing after three posts without an ack (radio off or out of
  range) until it hears from us. So signing in again is not tied to the phone's link,
  which is lost many times a day: only when the last login or post is over 12 hours old,
  the radio has restarted, or the user asks; one room at a time, at most every 10 minutes,
  off by default per room. A room that does not answer is tried less and less often, up to
  every 12 hours. It needs a saved password: the blank one does not start the pushing again.
- A restart is seen by the radio's uptime at the start of a session, compared with when
  the room was last heard (a post, an ack or the login).
- A room drops a post stamped earlier than our login, and the login carries the radio's
  clock. So a post gets the highest of: phone time, the latest time the last login
  sent can carry + 1 (also when no answer came: the room may have taken it), the last
  post + 1.
- The other way round, a login with a clock not later than our last post is dropped in
  silence, like a wrong password. So the radio's clock is looked at before each login and
  set forward when it has to be.
- The room takes nothing older than the newest it got. A second post on air would so make
  the tries of the first one useless: posts to one room go one after another, the next when
  the one before is delivered or given up. They also wait for a login under way, and a
  login with a password ends the tries of a post sent before it.
- Without a login of this app a post is refused ("log in first"), as on the server. An
  empty password resumes one made elsewhere.
- An old post is shown at the time it was written: the room's time, corrected by how far
  its clock was off at the login.
- A room keeps its last 32 posts in memory only, and of its users only the admins on
  flash. After its own restart the posts are gone, and everyone else's are dropped without
  a word until the next login. So when no try of a post was answered, the login is marked
  "stale": the screens ask for a new one, and login by itself makes it.
- Role "guest": the post is refused before it is sent, as the room would drop it silently.
- What the room sends again right after a login gives one alert at most, not one per post. This
  holds for 15 minutes: later an old date means that the room's clock went back.

**Cleaning up the radio's contacts** (`contact_cleanup.dart`, the screen of server mode).
As on a server the user picks a place (radio, phone, both) and then moves the ticked ones
(radio to phone, phone to radio) or deletes them for good (B18). Moving onto the radio goes
one contact per call (`bulk_push.dart`, for servers too), as neither side takes a list. It
also works without a filter; then nothing is ticked. The rules, and what always stays, are
the server's, but for a blocked contact (it may leave the radio, as it stays blocked on the
phone, but is never forgotten) and "a newer one of this name" (for contacts on the radio
only when that one is there too). What stays is checked once more when it is done.

**Repeaters.** The list is "My repeaters" (favourites, and those logged in to once, also
when only the phone has them) plus those on the radio; rooms have their own tab. A restart
of the radio means nothing to a repeater, so its login is never "stale". Owner and clock
need no login, but a known path: the question says how the answer comes back. Settings go field by field with a result each; the admin password goes last.
A region is moved only after the tree was read (the firmware lets a branch cut itself off,
and forgets "no flood"). Power off wants the node's name typed. The clock is set with
`time <epoch>`, not `clock sync`, which would send the radio's clock.

*Changing one* (`repeater_changes.dart`, rules in `cli_rules.dart`) goes over the console, so
it needs an admin. The node's answer decides, nothing is read back; one nobody knows is no
success. All values are checked before the first goes out. What differs in a batch:
- *Writing* ends at the first line without an answer: that field may be written, the rest is
  "not tried". A cancel waits for the answer to the line that went out.
- *Reading* goes on after a silence once the late answer came or 30 s passed (on air about a
  third of the first tries got none), and ends after two silences in a row. The server ends
  at the first.
- `reboot` and `poweroff` get no answer: they count as sent when the radio took the line.
- A saved password follows a new admin password only when the node repeated it.
- A move is refused below itself, and where the tree was cut off: neither the name nor the
  flags of the last region are sure then. "No flood" is put back also after a cancel, and
  after a silence, as the region may have been moved all the same.
- A tree without a line break at its end was cut, by the node or by the radio's frames.
- An answer that can only be that of another line counts as a silence.
- Numbers the firmware would wrap into one byte (`flood.max 300` becomes 44, with an `OK`)
  and an owner's text over 119 bytes are not sent. The server lets them through.

*Neighbours* come 14 to an answer, the one heard last first. A lost page ends the reading and
the screen says how many are missing. They carry four bytes of a key and are named after
the one contact that has it.

*Console*: only for an admin login, as the firmware is silent to all others. The line goes
as typed. The radio stamps it with its own clock, so there is nothing to keep in order here
(unlike a post in a room). What may lock the node out wants its name typed, and `region
load` is never sent (`cli_rules.dart`). No answer means "may have been done". The history
and the window are kept in a file on the phone, as in server mode; a new password is
masked in both, also where the node repeats it.

**The own radio.**
- *Console* (command 66, firmware 1.18+, protocol 14): hidden where the radio does not know it.
  `reboot` and `poweroff` never answer: that is no failure, and the queue is read before them.
  Its answer has a frame of its own, so none is taken for another's. After a `set` the
  settings are read back, as the engine needs the name. What the phone may lose its radio by
  (`poweroff`, `set wifi.`) wants the name typed. `get wifi.pwd` is masked.
- *Wi-Fi*: `set wifi.ssid`, `wifi.pwd`, `wifi.enabled` over that console, only in builds
  that know them. The password is written, never read (`get wifi.pwd` would show it).
  All of it counts after a reboot; another network wants its password said.
- *Identity key*: export and import. A radio with another key is another radio for the
  app: its history starts anew and the old one stays under the old entry. The key is shown
  after a warning, never stored, logged or put in the clipboard by itself; the screen
  forbids screenshots. A copy made on a tap is marked as a secret for Android.
  The queue is emptied first, or the import is refused. The import and the question for the new
  public key go as one unit, and nothing is sent, listed or renamed meanwhile: no message of the new identity comes under the old one. Then the
  engine lets go of the radio, and the UI adds an entry with the same addresses.
- *Factory reset*: the radio shuts its interfaces before it wipes itself, so it never
  answers: over Bluetooth the link goes, over Wi-Fi it stays and is silent. Neither proves
  anything. It gets a new key, so the engine waits for it to come back: another key is "wiped",
  the old one is a failure, and after 30 s without it the app says "probably". Over Bluetooth it
  looks at the name first (B3), without a link: a wiped radio shows "MeshCore-" and the first 8 digits
  of its new key, which needs no pairing. It listens for 60 s, as an ESP32 formats its flash first (a
  Heltec V4 was away for some 35 s), and then gives the key 20 s. The user types
  the radio's name; history on the phone stays. The user has to add the radio again: an ESP32 forgets
  its Bluetooth pairings as well.
- *Position from the phone's GPS*: exists in the position picker (one reading, on a tap).
  Writing a position that follows the phone into the radio is left out: it needs background location, which Play
  restricts.
- *The own place on the maps* (`own_place.dart`, B6) is the phone's, not the one stored in the
  radio, which goes about with the user. Read only while a map is in front and the app on the
  screen; not stored, logged, sent or written to the radio. A map asks for the permission once.
  Without a position the radio's is used and the map does not wait. Switched off per radio on its
  page, for one that stays in one place. On the route map of a message older than 15 minutes the
  line to it is dashed and a text says that it is the present place. A server's radio is always where its position says.

**Live RX log.** The engine sends packets to the UI only while the screen is open, by a
lease of 45 s the screen renews every 20 s, so a killed UI costs nothing. A screen that is
paused or in the background does not renew it. The last 300 in memory,
nothing stored. Shown: time, type, route, SNR, RSSI, size, region, and the text for
channels this radio has. It says that packets over 173 bytes are missing.

**What "parity" is measured by.** `feature-baseline.md`: every row marked 1.0 or direct is
done, or listed as an exception with a reason. Rows marked "later" stay for D6 and are
listed too.

The rows were gone through in the code on 2026-12-28. Not in direct mode, and why:
- *The server's own*: Path Analyzer (it needs days of listening around the clock; a small one over the
  phone's history may come in D6), archives by date, nightly cleanup, backups, devices signed in
  together, read state on several clients, delivery while the phone is away.
- *Position that follows the phone*: background location, see above.
- *Buzzer*: `set buzzer on|off` in the radio's console (firmware 1.19), no switch of its own.
- *Not in server mode either*, so both get them together, after the first beta: settings and
  console of a room server, alerts for a new contact and a full radio, search and map in the
  waiting list, telemetry that repeats by itself, a login by flood on demand, a channel that sends
  into no region while the radio has a default one, copying the own signed advert, setting up a
  new radio step by step, date dividers in chats.

**Parts**
1. The slot, operations over the port, `cliData` kept out of chats; trace, ping,
   discovery, telemetry of contacts. SimRadio learns to answer all of it, late and never.
2. Rooms.
3. Repeaters, reading: list, login, status, telemetry, clock, owner, neighbours, console.
4. Repeaters, writing: settings, regions, actions, removing neighbours.
5. The own radio (console, Wi-Fi, identity key, factory reset) and the live RX log.
6. The baseline gone through row by row; independent review; trial on both phones; texts
   for Play and testers; then the first beta (`docs/release/1.1.0-beta.1.md`).

Order by risk: part 1 proves the slot with questions that change nothing on other nodes;
writing to other people's infrastructure comes only after reading has worked on air.

## 17. What was weak in the first draft

- *Kick without a stored row:* a send during a service restart vanished. Hence
  the outbox.
- *Trusting `OK` after a timeout:* it would mark the wrong message as sent.
  Hence the barrier.
- *Deleting contacts missing from a full read:* one lost frame would have deleted
  a contact, and contacts with a zero change time are never listed. Hence the
  check by key.
- *Two connections migrating at once:* see section 1.
- *`devices` in `config.json`:* an older build ignores the list, but drops it
  when it saves. The histories stay in their own files, so adding the radio
  again brings everything back. Accepted for a downgrade.
- *Adding a radio* must learn its key first and may need Android's pairing or USB
  dialog, which needs an activity. So the UI isolate opens the radio once, reads
  the key, closes the link, and only then the service connects. This is the one
  exception to "the UI never opens the radio", and it is refused while a radio
  is connected.
