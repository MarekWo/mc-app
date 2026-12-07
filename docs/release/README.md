# Cutting a test release (Play internal testing)

The steps every beta so far followed. Each needs Marek's yes (build, upload, guide publication).

1. **Version:** `pubspec.yaml` `version: X.Y.Z-beta.N+<versionCode>`, `lib/core/app_info.dart` `appVersion` (a test
   checks they match), `docs/testers/index.html` (lead and footer). Notes in `docs/release/<version>.md`: what changed,
   Play "What's new" en-US and pl-PL (at most 500 characters each), the Play Console checklist (permissions, Data safety,
   schema changes). Commit `release: <version> (versionCode N): <summary>` and push.
2. **Build.** Fixed locations, every time and in every shell (Claude's tools too):
   Flutter `F:\Dev\flutter\bin`, `PUB_CACHE=F:\Dev\pub-cache`, `GRADLE_USER_HOME=F:\Dev\gradle-home`.
   - First, without passwords, prove `flutter build apk --flavor prod --release` works (debug signing). Each failed
     signed run costs Marek another password entry.
   - Then Claude writes a small `.ps1` in its scratchpad that sets PATH, `PUB_CACHE` and `GRADLE_USER_HOME`, does
     `Set-Location F:\Dev\mc-app` and calls `.\tool\build_release.ps1`, and runs it in a **new** tab of the Claude app's
     Terminal panel (`run_in_terminal` refuses computed command lines, hence the wrapper; a tab Marek typed in cannot be
     reused). Marek types only the keystore and key passwords there. From his own PowerShell window the same three
     variables must be set first.
   - The script runs `flutter pub get`, builds the bundle and the universal APK, and checks the signer.
   - Why `PUB_CACHE` is pinned: processes of the Claude desktop app see `%LOCALAPPDATA%` redirected to
     `AppData\Local\Packages\Claude_*\LocalCache\Local`. With the default pub cache, a `pub get` from Claude writes a
     `.dart_tool/package_config.json` naming a cache other shells cannot see, and the compile fails with hundreds of
     errors in the Flutter SDK (`notifyListeners`, `Listenable`, `Error when reading '/C:/Users/.../Pub/Cache/...'`).
     Seen 2026-12-07.
   - **One build at a time in `F:\Dev\mc-app`**: nothing else (tests, analyze, another build) may run there during
     the signed build. 1.0.0-beta.8 went to Play without `libsqlite3.so` and `libfzx.so` because a second build ran at
     the same moment; the app could not open its database on any phone. The script now refuses a bundle without the
     native libraries; the wrapper runs `flutter clean` first.
   - Known false alarm: "failed to strip debug symbols" on `appbundle`; the script goes on when this run wrote the
     bundle. Release lint is off (it crashes under JDK 17).
3. **Keep the files** in `F:\Dev\mc-app-release\<version>\`: `app-prod-release.aab`, `app-prod-release.apk` and a copy
   of `docs/release/<version>.md`. Record their sha256, the signer (SHA-256 `425857B3...BE9BD230`, the published app's)
   and `aapt dump badging` (package `it.wojtaszek.mc.wrapper`, versionCode, versionName) in the session's notes.
4. **Upload** (Marek): Play Console, internal testing, create release, the `.aab`, name `<version> (<versionCode>)`,
   the notes.
5. **Tester guide** (with Marek's yes): publish `docs/testers/index.html` on meshcore.marwoj.net, keeping the previous
   copy as `index.html.bak-<old version>`.
