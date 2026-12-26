# First beta with direct mode: texts for Play

A draft for the release that first carries direct mode (stage D3, part 6). When the version is cut, the notes and the
checklist go into `docs/release/<version>.md`. The declaration and the video are needed once, before the upload.

## What changes for Google Play against 1.0.0-beta.23

| In the merged manifest | Why |
|---|---|
| `BLUETOOTH_SCAN` (`neverForLocation`), `BLUETOOTH_CONNECT` | finding and connecting the user's radio, Android 12+ |
| `BLUETOOTH`, `BLUETOOTH_ADMIN` (up to Android 11) | the same on older systems; the search there also needs the location permission, already declared for the map |
| `FOREGROUND_SERVICE_CONNECTED_DEVICE`, service type `connectedDevice` next to `remoteMessaging` | keeping the link to the radio in the background: **new declaration, with a video** |
| `CHANGE_NETWORK_STATE` | lets that service start for a USB or Wi-Fi radio without a Bluetooth grant (Android 14+) |
| `WAKE_LOCK` | short locks with an end, around a message sent to a radio |
| USB attach filter, features `bluetooth`, `bluetooth_le` and `usb.host` (not required) | a radio on a cable; no phone is excluded |

Not used: `USE_EXACT_ALARM`, `SCHEDULE_EXACT_ALARM`, `REQUEST_IGNORE_BATTERY_OPTIMIZATIONS`, background location.

## Declaration: foreground service type `connectedDevice`

Play Console, Policy, App content, Foreground service permissions. The `remoteMessaging` declaration stays as it is.
The names of the choices in the form may differ; pick the one for a connection to an external Bluetooth, USB or network
device.

**What the feature does**

> mc-app is a messenger for MeshCore, a text messaging network of small LoRa radios. The user connects the app to
> their own radio over Bluetooth Low Energy, a USB cable or the local network. The radio passes messages from the mesh to
> the app and sends the user's messages. The foreground service holds this connection, so that messages arrive and are
> confirmed while the app is not on the screen.

**How the user starts and stops it**

> It starts only when the user adds a radio and connects it, or switches it on in the list of devices. A radio left
> switched on is connected again after a restart of the phone. A permanent
> notification shows the name of the radio and the state of the connection. The user ends it with the switch next to the
> radio or with "Disconnect". One radio is connected at a time.

**What happens if the work is deferred or interrupted**

> The radio keeps only a short queue of messages. While the connection is down, new messages are late, and
> older ones can be lost for good when the queue is full. Delivery confirmations of sent messages are missed too.

## Shot list for the video

One take of about 60 to 90 seconds, recorded on the phone, app language English. Use a radio and a channel whose names
and messages may be public. Before recording: remove the radio from the app and from Android's Bluetooth settings, and
switch off alerts of other apps.

1. Start screen of mc-app: tap **Add device**, then **Search for radios**. Android's question about nearby devices: allow.
2. The radio appears in the list: tap it, type its PIN in Android's pairing window, wait until the chats open.
3. Open a channel and send a short message; it shows as sent.
4. Press Home. Pull down the shade: mc-app's permanent notification with the name of the radio, connected.
5. Lock the phone. Another radio sends a message; the alert comes on the lock screen (Notifications must be on).
6. Unlock, tap the alert: the conversation opens with the message.
7. Back on the start screen: switch the radio off. Pull down the shade: the permanent notification is gone. (With a
   paired server and notifications on it stays for the server, so record without a server.)

Upload it where the form accepts a link (for example YouTube, unlisted).

## Data safety

No new answer expected: nothing goes to the developer. Messages, contacts and the settings of a radio stay in the app's
own storage on the phone; what the user sends goes to their radio. Location: Android 11 and older ask for it so that a
Bluetooth search works; the app reads no position for that. Check the answer for location against this text.

## Release notes for Play ("What's new", at most 500 characters each)

<en-US>
New: Add device. Connect the app straight to a MeshCore radio over Bluetooth, USB or Wi-Fi, without a server: channels, direct messages, contacts, map, routes, search, radio settings and notifications. One radio at a time, next to your servers. Messages come only while the phone is near the radio. Not yet with a radio: rooms, repeater tools, trace and ping, telemetry of contacts, observer.
</en-US>

<pl-PL>
Nowość: Dodaj urządzenie. Połącz aplikację wprost z radiem MeshCore przez Bluetooth, USB lub Wi-Fi, bez serwera: kanały, wiadomości prywatne, kontakty, mapa, trasy, wyszukiwanie, ustawienia radia i powiadomienia. Jedno radio naraz, obok serwerów. Wiadomości przychodzą tylko, gdy telefon jest blisko radia. Jeszcze bez pokoi, narzędzi repeaterów, trace i ping, telemetrii kontaktów i observera.
</pl-PL>

## Checklist (Marek, Play Console)

1. Record the video and file the declaration above.
2. Internal testing, Create new release, `app-prod-release.aab`, the notes above. The Console lists the new permissions.
3. App bundle details: the number of supported devices must not fall (all new features are optional).
4. Publish the tester guide.
