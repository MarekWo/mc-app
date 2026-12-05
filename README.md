# mc-app

Native client for **mc-server** (the server of [mc-webui](https://github.com/MarekWo/mc-webui), version 3), a self-hosted
companion for MeshCore radios. Android first; Windows and Linux later.

Status: **development skeleton (stage 4.2)**. It pairs with a server, syncs conversations and messages into a local
database, shows them read-only, and delivers notifications through a background connection. Sending and the rest of
the 1.0 scope come next. This is not the official MeshCore app.

## What works

- Servers: several servers, pairing by QR code or typed code, optional reverse-proxy HTTP Basic login per server.
  The device token and the proxy password live in Android's secure storage and are never logged.
- `GET /api/v1/server` check: 2.x servers get an "update your server" screen; servers that need setup or a newer app
  say so.
- Local database (drift/SQLite), one per server and radio, filled from `/api/v1/sync` with cursors and
  `resync_required`. A cold start without network shows the last synced data.
- Background notifications: a foreground service (`remoteMessaging`) holds one WebSocket per server, shows alerts,
  catches up with `/api/v1/notifications` after every reconnect and never shows a message twice. It reconnects as soon
  as the network returns. The service and its permanent notification run only while the in-app notifications switch
  is on.
- Battery optimisation: the app explains why the exemption matters, opens the system list of exemptions, shows the
  state and warns while it is missing.
- English and Polish.

## Architecture

```
lib/
  core/            app-wide pieces: MeshBackend interface (ADR-002), HTTP setup, storage, logging
  features/
    servers/       server list, probe, pairing (QR and code)
    sync/          drift database, sync engine, RemoteBackend, per-server session
    realtime/      WebSocket client (ping, liveness, backoff, reconnect on network return)
    notifications/ background service, alert de-duplication and catch-up, battery exemption
    conversations/ conversation list and message view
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
flutter build apk --debug
```

The development application id is `it.wojtaszek.mcapp.dev`, so it installs next to the published wrapper app.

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
flutter_local_notifications, connectivity_plus, flutter_zxing.

## Privacy rules for this repository

The history will become public. Never commit tokens, passwords, server addresses with credentials, keystores,
logcat dumps or other people's data. Test fixtures use made-up keys and `example.org` addresses.

## Licence

MIT, see [LICENSE](LICENSE).
