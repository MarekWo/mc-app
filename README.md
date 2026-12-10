# mc-app

Native client for **mc-server** (the server of [mc-webui](https://github.com/MarekWo/mc-webui), version 3), a self-hosted
companion for MeshCore radios. Android first; Windows and Linux later.

Status: **first test release (stage 4.3, 1.0.0-beta)**. It pairs with a server, syncs conversations and messages into a
local database, sends to channels and contacts, and delivers notifications through a background connection. Contacts,
map, rooms, radio settings and the rest of the 1.0 scope come next; until then the server's own web UI opens inside
the app. This is not the official MeshCore app.

## What works

- Servers: several servers, pairing by QR code or typed code, optional reverse-proxy HTTP Basic login per server.
  The device token and the proxy password live in Android's secure storage and are never logged.
- `GET /api/v1/server` check: 2.x servers get an "update your server" screen and can be kept in the list to open their
  web UI; servers that need setup or a newer app say so.
- Sending to channels and contacts: every send has a random `client_id` and is kept in a local outbox until the
  server confirms it, so a lost answer is repeated without a double send. When the radio itself did not answer (it may
  be on air), the user decides whether to send again. `X-MC-Radio` goes with every write. Byte counter from the radio's
  limits (`GET /device`), delivery state of direct messages, "repeat on air" for own channel messages.
- Read markers move only while a conversation is on screen; older messages load on scroll (`before`).
- Notifications: one per conversation with its newest messages (Android MessagingStyle), removed when the
  conversation is read on any device; a tap opens the conversation, also from a cold start.
- The server's web UI screens the app has no native version of, inside the app (API revision 8): Path Analyzer (from a
  message's route map, a repeater, a contact), a repeater's settings, regions, neighbours and command line, contact
  cleanup, a day's archive, analyzer links and, for the owner, observer / MQTT, diagnostics, system log, console,
  backups and updates. The web view is signed in from the device token (a one-time code, form-POSTed, never logged),
  with the device's role, the app's theme and language and without the web UI's own navigation; a screen closed in
  the page returns to the app. Older servers: the "Full web UI" with its own login, as before. The proxy login is
  answered from the stored one.
- On the first start after replacing the old WebView app (same application id), its saved server addresses and proxy
  logins are offered for pairing.
- Optional diagnostic log (Settings) in `Android/data/<application id>/files/logs`, without message texts or secrets.
- Local database (drift/SQLite), one per server and radio, filled from `/api/v1/sync` with cursors and
  `resync_required`. A cold start without network shows the last synced data.
- Background notifications: a foreground service (`remoteMessaging`) holds one WebSocket per server, shows alerts,
  catches up with `/api/v1/notifications` after every reconnect and never shows a message twice. It reconnects as soon
  as the network returns. The service and its permanent notification run only while the in-app notifications switch
  is on.
- Battery optimisation: the app explains why the exemption matters, opens the system list of exemptions, shows the
  state and warns while it is missing.
- Notification settings per channel (every message, a notification profile, muted), the server's shared profiles
  (mention, text and sender rules) and room mute. The server decides which message alerts (one rule set for the
  unread badges, its web UI and the alerts this app shows); the app only edits the settings. `/api/v1` has no mute
  for direct messages.
- Search in messages, in every chat or in one; a result opens the chat at the message.
- Room settings for the owner: mute, automatic login, what viewers may do, the saved password (kept by the server).
- Paired devices for the owner: list, revoke, and a one-time pairing code with its QR for a new device.
- English and Polish.

## Architecture

```
lib/
  core/            app-wide pieces: MeshBackend interface (ADR-002), HTTP setup, storage, logging
  features/
    servers/       server list, probe, pairing (QR and code)
    sync/          drift database, sync engine, outbox (sending), RemoteBackend, per-server session
    realtime/      WebSocket client (ping, liveness, backoff, reconnect on network return)
    notifications/ background service, alert de-duplication and catch-up, battery exemption
    conversations/ conversation list, message view and composer
    webui/         the server's web UI in a WebView
    settings/
  l10n/            ARB files (en, pl) and generated localizations
packages/mc_api/   API client generated from api/openapi-v1.json (do not edit)
api/               the server's OpenAPI contract, pinned (see api/SOURCE.md)
```

- **UI depends on `MeshBackend` only** (`lib/core/backend/mesh_backend.dart`), never on HTTP or the generated client.
  `RemoteBackend` is the 1.0 implementation; direct mode (BLE/USB/TCP to a radio) will add another.
- **One socket per server.** With notifications on, the service isolate owns the socket and sends the UI "something
  changed" hints; the UI isolate runs `/sync` into the database. With notifications off, the UI opens its own socket
  while the app is in the foreground.
- **State management: Riverpod** (MIT). Chosen over Bloc because the app is mostly streams from a database and a few
  long-lived objects per server: Riverpod gives dependency injection and stream providers without a class per state,
  works outside the widget tree (sessions, service control) and needs no code generation. Bloc would add an event and
  state class per screen for little gain here.

## Building

Requirements: Flutter 3.50.1 (Dart 3.14), JDK 17, Android SDK (compileSdk 37, NDK for the QR scanner's native code).

```sh
flutter pub get
flutter test
flutter build apk --debug --flavor dev
```

Two flavours:

| Flavour | Application id | Use |
|---|---|---|
| `dev` | `it.wojtaszek.mcapp.dev` | development; installs next to the published app |
| `prod` | `it.wojtaszek.mc.wrapper` | releases: the id of the published mc-webui WebView app, which mc-app replaces on Google Play (ADR-005) |

Release builds use R8. The version (`pubspec.yaml`, `version: <name>+<code>`) must stay above versionCode 6 (the last
WebView app). Do not install a `--split-per-abi` build on a phone: Flutter adds 1000 per ABI to the version code and the
Play build could no longer update it.

### Signed release

Signing is read from a properties file outside the repository (`$MC_APP_SIGNING`, else
`~/.mc-app/signing.properties`) with `storeFile`, `keyAlias` and optionally `storeType`. Passwords are never stored:
`tool/build_release.ps1` asks for them and passes them to Gradle through the environment of that one build. It builds
the app bundle for Play and one universal APK, and prints the signer's certificate. Without the file or passwords a
release build is signed with the debug key (fine for testing, refused by Play).

Generated code is committed: the drift tables (`*.g.dart`), the localizations (`lib/l10n/app_localizations*.dart`) and
`packages/mc_api`. After changing tables or ARB files run `dart run build_runner build` and `flutter gen-l10n`; CI fails
when they are out of date.

### Regenerating the API client

`tool/generate_api.sh` runs openapi-generator 7.28.0 in Docker (`dart-dio`, `json_serializable`, unknown enum values
mapped to a default case) and then build_runner. Update `api/openapi-v1.json` and `api/SOURCE.md` together with the
generated package.

## Dependencies and licences

Only MIT, BSD and Apache-2.0 libraries, no Google Play services, Firebase or ML Kit (the QR scanner is `flutter_zxing`,
zxing-cpp based). Main ones: flutter_riverpod, drift, dio, flutter_secure_storage, flutter_foreground_task,
flutter_local_notifications, connectivity_plus, flutter_zxing, webview_flutter, url_launcher, cached_network_image and
flutter_cache_manager (image previews in chats; sqflite underneath).

## Privacy rules for this repository

The history will become public. Never commit tokens, passwords, server addresses with credentials, keystores,
logcat dumps or other people's data. Test fixtures use made-up keys and `example.org` addresses.

## Licence

MIT, see [LICENSE](LICENSE).
