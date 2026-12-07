# Cutting a test release (Play internal testing)

The steps every beta so far followed. Each needs Marek's yes (build, upload, guide publication).

1. **Version:** `pubspec.yaml` `version: X.Y.Z-beta.N+<versionCode>`, `lib/core/app_info.dart` `appVersion` (a test
   checks they match), `docs/testers/index.html` (lead and footer). Notes in `docs/release/<version>.md`: what changed,
   Play "What's new" en-US and pl-PL (at most 500 characters each), the Play Console checklist (permissions, Data safety,
   schema changes). Commit `release: <version> (versionCode N): <summary>` and push.
2. **Build** in a normal PowerShell window (Marek types the keystore and key passwords):
   ```
   cd F:\Dev\mc-app
   .\tool\build_release.ps1
   ```
   It runs `flutter pub get`, builds the bundle and the universal APK, and checks the signer. The `pub get` matters:
   processes started by the Claude desktop app (its Bash/PowerShell tools) see `%LOCALAPPDATA%` redirected to
   `AppData\Local\Packages\Claude_*\LocalCache\Local`, so a `pub get` run there writes a
   `.dart_tool/package_config.json` naming a pub cache that a normal window cannot see; the compile then fails with
   hundreds of errors in the Flutter SDK (`notifyListeners`, `Listenable`, `Error when reading '/C:/Users/.../Pub/Cache/...'`).
3. **Keep the files** in `F:\Dev\mc-app-release\<version>\`: `app-prod-release.aab`, `app-prod-release.apk` and a copy
   of `docs/release/<version>.md`. Record their sha256, the signer (SHA-256 `425857B3...BE9BD230`, the published app's)
   and `aapt dump badging` (package `it.wojtaszek.mc.wrapper`, versionCode, versionName) in the session's notes.
4. **Upload** (Marek): Play Console, internal testing, create release, the `.aab`, name `<version> (<versionCode>)`,
   the notes.
5. **Tester guide** (with Marek's yes): publish `docs/testers/index.html` on meshcore.marwoj.net, keeping the previous
   copy as `index.html.bak-<old version>`.
