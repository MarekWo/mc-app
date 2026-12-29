# WebView → mc-app migration

A series started in the testing week of December 2026 (mc-webui `docs/v3/test-feedback-2026-12.md`, T10).
The tools the app still opens in a WebView of the server's web UI get native screens, one part at a time.
Marek names each part; one coordinating session keeps this file up to date.

Rules for every part:

- Built on the branch the next beta comes from (parts 1-2 shipped in 1.0.0-beta.17; part 3 is cut from `main` at
  `8e1c328`). Nothing is merged into `main` without Marek's yes. No version bump or release in a part.
- `/api/v1` as it is. A part that needs an API change stops and is reported; the mc-webui repo is not edited here.
- One commit (or a small series) per part, strings in EN and PL, widget tests, `flutter analyze` clean.
- When a native screen replaces a web tool, the web tile goes away (no two ways to the same thing).

## Web tools the app opens

| Where in the app | Tool (web path) | Who | State |
|---|---|---|---|
| Repeater page, "In the web UI" | Command line (`/repeaters/manage?tool=cli`) | owner | **native, part 1** (`RepeaterConsolePage`) |
| Repeater page, "In the web UI" | Settings (`tool=settings`) | owner | **native, part 3** (`RepeaterSettingsPage`) |
| (not offered by the app before) | Actions (`tool=actions`: adverts, clock, reboot, power off) | owner | **native, part 3** (menu of the settings screen) |
| Repeater page, "In the web UI" | Regions (`tool=regions`) | owner | **native, part 4** (`RepeaterRegionsPage`) |
| Repeater page, "In the web UI" | Neighbours (`tool=neighbors`) | owner | **native, part 2** (`RepeaterNeighboursPage`) |
| Repeater page (no section since part 4) | Path analyzer: messages routed through it (`token=`) | all | web |
| Repeater page (server without `web.embed`) | The whole repeater page (`/repeaters/manage`) | owner | web |
| Web tools | Path Analyzer (`/path-analyzer`) | all | web |
| Web tools | Archive of a day (`/?archive=`) | all | web |
| Web tools, Contacts menu | Contact cleanup (`/contacts/manage?section=cleanup`) | all (writes: owner) | web |
| Web tools, Radio tab | Analyzer templates (`/?open=settings&tab=analyzer`) | all | native on revision 10 (`analyzers.write`), web before |
| Web tools, Radio tab | MQTT observer (`/?open=settings&tab=observer`) | owner | native on revision 10 (`observer`), web before |
| Web tools | Diagnostics (`/?open=settings&tab=diagnostics`) | owner | web |
| Web tools | System log (`/logs`) | owner | web |
| Web tools | Console of the companion radio (`/console`) | owner | web |
| Web tools | Backups (`/?open=backups`) | owner | web |
| Web tools | Updater (`/?open=updater`) | owner | web |
| Web tools, server list | The whole web UI (`/`) | all | web (stays: the fallback for everything) |
| Contact details | Path Analyzer: messages of a sender / through a repeater | all | web |
| Route map | Path Analyzer: one message and its copies | all | web |

## Parts

### Part 1: repeater command line (T10), 2026-12-14

`lib/features/radio/repeater_console_page.dart`, `repeater_console.dart`; the repeater page's new "Command line"
section opens it (owner). `MeshBackend.repeaterCli` runs the operation `repeater.cli`.

- Commands go out as typed (only the blanks around them are dropped, as the server does), so custom firmware
  commands pass. One at a time; cancel while it waits when the server allows it. No auto-retry: a command that got
  no reply "may have been done" (the kind is not read-only).
- History per server and repeater (50 commands, no repeats, newest first in the picker) and the transcript of the
  last 100 commands with replies, kept in `data_<server>_repeater_console.json` (removed with the server). Older
  entries are faded above a line, as in the web Console. The menu clears the history or the window, each alone.
- The console's state lives in a provider per server and repeater (`cliConsoleProvider`), not in the page: a
  reply that comes after the page closed still lands in the transcript, and the page opened again shows the command
  still waiting. `repeater.cli` came with the rest of G9 (mc-webui `b098ad6`, the same commit as `repeater.login`),
  so no feature check: every server the repeater page works with has it.
- As in the companion's Console, a history button sits left of the field (newest first). The quick commands under
  the window are the user's favourites, shared by every repeater (`cliFavoritesProvider`,
  `repeater_console_favorites.json`): the menu opens an editor to add (the field's text is offered), remove, reorder
  and restore the defaults (`ver`, `clock`, `get name`, `get radio`, `get tx`, `neighbors`). Added 2026-12-14 at
  Marek's request.
- Commands that carry a secret (`password …`, `set guest.password …`, `set prv.key …`) are never kept in the
  history and show masked (a tap puts back only the command words); the server masks a changed admin password in the
  reply. Replies are stored as they came: `get guest.password` leaves that password in the transcript file until the
  window is cleared.
- Lock-out commands (`poweroff`, `shutdown`, `erase`, `start ota`, `clkreboot`, `tempradio`, `set radio`,
  `set freq`, `set prv.key`) ask for the repeater's name and send it as `confirm_name`. `start ota`, `tempradio` and `clkreboot`
  ask with a button only. For the others letters and digits of the name are enough, and a name without any gets a
  button. The app always sends the real name (B11, 2026-12-29). The server refuses them
  without it with a bare 400 `invalid_request` (no field), so the app keeps its own copy of the list, in step with
  `_LOCK_OUT` in mc-webui `app/domain/repeater_cli.py`. A server-side change of that list needs the copy updated.
- 160 bytes per command are checked on the phone; the server's own words are shown for its refusals (the 159-byte
  limit of an old companion, `region load`).

### Part 2: repeater neighbours (T11), 2026-12-14

`lib/features/radio/repeater_neighbours_page.dart`; the repeater page's new "Neighbours" section opens it (owner),
above the command line. Branch `claude/webview-neighbours`, cut from part 1 (`8440992`).

- Opening the page is the request for the list (`repeater.neighbours`, needs a login, cancellable), as the web pane
  loads on opening; refresh in the bar and by pulling down. No retry by itself.
- Names and positions are the server's (it looks the 4-byte prefix up among the radio's contacts, then the stored
  ones); an unknown one shows as `[prefix]`, as on the web. The count says "N read" when `fetched < total`.
- A row opens its details (prefix, SNR, heard, position) with links to the one contact of ours with that prefix and
  to the map, and Remove for an admin. Remove one and remove all are two backend calls
  (`repeater.neighbour_remove` with `prefix` or `all: true`; the backend refuses an empty or odd prefix before
  anything is sent), each asked first. Only the outcome `applied` counts as done and reloads the list; `refused`,
  `unsupported` and `failed` show what the node said; no reply says it may have been done.
- Discover neighbours (`repeater.action` `discover_neighbours`, admin) as in the web menu: the list is not read
  after it, the answers come to the repeater over the next minute.
- The map (when anyone has a position): the repeater (its contact's position) in the middle, dashed lines coloured by
  SNR, a note with how many have a position; a tap on a neighbour opens its details on the list page.
- Export (Marek's request, 2026-12-14, beyond the web pane): the menu's "Export as CSV" hands the list as it was read
  to Android's share sheet (save, send in another app), for everyone with the list. File
  `neighbours_<repeater>_<yyyymmdd-hhmm>.csv`, UTF-8 with a BOM, CRLF, columns `prefix, name, snr_db,
  heard_secs_ago, heard_at` (UTC, counted back from the answer's time), `lat, lon`.
- Admin actions are hidden for a repeater the server lists without an admin session; for an unlisted one they show
  unless this page's own login was a guest's, and the server checks.
- All three kinds came with `repeater.cli` (mc-webui `b098ad6`): no feature check.
- The app bars of both tools (and the console's, 2026-12-14) show the tool's name over the repeater's
  (`toolTitle` in ui_helpers.dart): one line "name: tool" lost the tool's name to a long repeater name.
- Phone check 2026-12-14 10:30 (S20 FE, dev debug APK, server mc-marwoj dom, PL-KRA Wegrzce 2, admin): the first
  read got no answer (RadioTimeout after ~20 s), Marek's retry brought 18 neighbours with names; the map placed 17;
  the remove dialog was opened and cancelled. 10:47, with Marek's yes: removed one neighbour (PL-KR ZG TEST RPT,
  prefix bba35fc4, last heard 8 days before): the repeater answered OK within ~5 s, the note said it was removed,
  the list read again had 17 without it. Remove all and discover were not sent on the real repeater.

### Part 3: repeater settings (T13), 2026-12-14

`lib/features/radio/repeater_settings_page.dart`, `repeater_settings.dart`; the repeater page's new "Settings"
section opens it (owner), above the neighbours. Branch `claude/webview-settings`, cut from `main` at `8e1c328`.

- The 26 fields of the web pane (`SETTINGS_SECTIONS` in mc-webui `repeater-manage.js`, `SETTING_FIELDS` in
  `app/domain/repeater_cli.py`) in six groups: identity (name, latitude, longitude, owner info), passwords (admin,
  guest), radio (parameters, TX power, RX gain), adverts and flooding (two intervals, three hop limits), repeating
  (repeat, guest access, multiple ACKs, loop detection, duty cycle), advanced (path hash mode, the three delays,
  interference threshold, AGC reset, CAD). The web help texts come along (hold a row), with the CLI name.
- As in the web pane nothing is read on opening (one trip over the mesh per field, up to 30 s each): read all (app
  bar), a group, one field, and "Read them" for the fields that got no answer (`not_tried` after a lost reply).
  Values read are kept per server and repeater in `data_<server>_repeater_settings.json` (removed with the server)
  and shown marked "from an earlier read (when)" until read again. Passwords are never kept: the guest password
  read is masked (eye to show) and lives in memory only; the admin password is write-only.
- Reading and writing run in a provider per server and repeater (`repeaterSettingsProvider`), so they finish and
  land after the page closed. `repeater.settings.read` / `.write` / `repeater.action` came with `repeater.cli`
  (mc-webui `b098ad6`): no feature check.
- Progress: the server sends `operation.progress` ({field, status, done, total}) on the WebSocket only. The ws client
  used to drop operation frames; it now hands them to `RemoteBackend`, and `MeshOp.progress` carries them (the
  polled result stays what counts; without the socket the bar is indeterminate). Read and write are cancellable
  (the server stops before the next field; a write already sent is waited for).
- Values travel as the CLI writes them, normalised as the web pane does (`70.0%` → `70.0`, owner info `|` ↔ lines,
  the four radio parts, `multi.acks` 0/1, an unknown loop-detection level kept as a choice). An on/off field that
  answers anything else is "not supported" (the rxgain fall-through of firmware ≤1.16). Only a field with a known
  value is editable (the admin password always is).
- Before sending, the phone refuses what the server's `check_setting` refuses (one bad value fails the whole write
  with a 400): 31 bytes for the name, 15 for passwords without blanks around, no control characters, not empty
  except owner info, 160 bytes for the whole command; and what is no value at all: not a number, a position off
  the globe, radio parameters outside 150–2500 MHz / 7–500 kHz / SF 5–12 / CR 5–8. The web pane's ranges, whole
  numbers and the AGC multiple of 4 are only a warning under the field (the web pane does not enforce them either):
  the value can be set and the node decides. A decimal comma is taken as a point.
- Only the changed fields are written, in one `repeater.settings.write`, after a dialog listing old → new
  (passwords masked). The radio parameters need the repeater's name typed (as the console's `set radio`); the admin
  password is typed twice and needs "I understand"; a name change, repeating off and a new position carry a note.
  `settings.write` takes no `confirm_name`, so these are the app's own. Per field afterwards: written, written but
  needs a reboot (a banner with Reboot), not supported (no longer editable), refused with the node's words, or no
  reply: "may have been written, read it again" (louder for the admin password). A refused field keeps its change
  for another try. The server's follow-up of the saved passwords (`saved_password`, `room_password`, `warning`) is
  shown; the app does not sync them itself.
- The web UI's Actions pane, which the app never offered, is the menu: zero-hop advert, flood advert (asked first),
  clock sync, reboot (asked first; `sent` is its normal outcome) and power off (the name typed, sent as
  `confirm_name`; the server compares it with the contact's advertised name).
- Leaving with changes not written asks first.
- Phone check 2026-12-14 ~14:40 (S20 FE, dev debug APK of `365db65`, server mc-marwoj dom, PL-KRA Wegrzce 2, admin):
  read all started from the app; Marek had to read the fields that got no answer again several times (the
  repeater answers poorly, see T13 follow-up), then all 25 had values: radio 869.6179809 MHz · 62.5 kHz · SF 8 ·
  CR 8, TX 22, RX gain on, CAD on, duty cycle `10.0%` shown as 10.0 %, guest password masked. Nothing written.
- Not done: the regions, which the web pane opens from its settings, stay a web tile (part 4 candidate). After a
  name change the app bars keep the old name until the contacts are read again.

### Part 4: repeater regions, and the repeater page tidied, 2026-12-15

`lib/features/radio/repeater_regions_page.dart`; the repeater page's "Regions" row opens it (owner). Branch
`claude/repeater-regions`, cut from `main` at `ff04537` (beta.18).

- `repeater.regions.read` (the tree and the default scope, two round trips; `default_known` false when the second
  reply was lost) and `repeater.regions.edit` (add, remove, allow_flood, deny_flood, set_home, move, set_default,
  clear_default, save). Both came with `repeater.cli` (mc-webui `b098ad6`): no feature check.
- Opening the page is the read, as the web pane; refresh and pull to read again. The tree indented by depth, flood
  allowed or denied, the home mark. A row opens its actions: flood, home, move, delete; the root `*` (packets
  without a region) only flood and home. One command at a time, none retried.
- Flood, home and the default change the list in place (the command says what it did); add, delete and move read
  the tree again. A refusal shows the node's words and reads nothing.
- Add: the firmware's name rule (`-`, `$`, `#`, digits, bytes from `A`; 30 UTF-8 bytes) and no name the tree has
  (`region put` of an existing name moves it and allows its flood with none of the move's care). Move: never into
  itself or a region under it; the same place sends nothing; `flood_restored` false is a warning (it now allows
  flood).
- The default scope from a dialog; never applied from an unread one (nothing is chosen then). It is saved by the
  node at once.
- Unsaved: from the edit's `unsaved`, and after an unanswered edit (it may sit in the node's memory): a banner with
  Save. The flag lives in a provider per server and repeater (`regionsUnsavedProvider`), so leaving and coming back
  keeps it; leaving with it asks first.
- A cut tree (`truncated`) says so and locks its last row (the name may be cut and the firmware takes a part of a
  name for the region it begins).
- The web pane's long texts are behind (i) bubbles.

The repeater page at Marek's request (same day): no "In the web UI" section; no headers over single tools (status,
telemetry, clock, settings, neighbours, command line); Session and Diagnostics keep theirs. The session row shows
the role (Admin / Guest) and the last login; the whole state, the reconnect note, the saved password and the
node's clock at the login are in an (i) bubble, red when the session is stale or the password was not saved. Login
errors stay on the screen. Regions and "Path analyzer" ("Recent messages this repeater passed on", the web UI)
sit before the diagnostics; a server without `web.embed` gets "More in the web UI" there instead.

`InfoHint` (`ui_helpers.dart`) is the app's one way to an explanation from now on: an (i) icon, a tap shows the
text in a bubble, a tap anywhere hides it. Other screens still carry long hint texts: a later sweep.

The route map (same day): no name tags next to the hops and the sender (they overlapped); the legend under the map
has the names. A tap on a hop or the sender opens a bubble (number, name, type, key, last advert; a tap opens the
contact), a map tap closes it. Lines 2.5 px (shown route) and 2 px (the other copies), were 4 and 3. The trace map
shares the drawing: no name tags there either, its SNR tags stay.

## Next

Waiting for Marek. Candidates: the hint-text sweep to (i) bubbles, then the web tools list.
