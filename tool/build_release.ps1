# Builds the signed test release of mc-app (prod flavour, application id
# it.wojtaszek.mc.wrapper): an app bundle for Play and one universal APK for a
# phone (same versionCode as the bundle; no per-ABI split, see build.gradle.kts).
#
# Signing: a properties file outside the repository with storeFile, keyAlias
# and storeType (path: $env:MC_APP_SIGNING, else ~\.mc-app\signing.properties).
# The passwords are asked for here, live only in this process's environment
# for the Gradle run, and are cleared at the end.
#
# Run from the repository root in PowerShell:  .\tool\build_release.ps1
param(
    [switch]$SkipApk
)
$ErrorActionPreference = 'Stop'

$props = if ($env:MC_APP_SIGNING) { $env:MC_APP_SIGNING } else { Join-Path $HOME '.mc-app\signing.properties' }
if (-not (Test-Path $props)) { throw "No signing properties at $props" }

function Read-Secret([string]$prompt) {
    $s = Read-Host -AsSecureString $prompt
    $b = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($s)
    try { return [Runtime.InteropServices.Marshal]::PtrToStringBSTR($b) }
    finally { [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($b) }
}

$env:MC_APP_STORE_PASSWORD = Read-Secret 'Keystore password'
if (-not $env:MC_APP_STORE_PASSWORD) { throw 'No keystore password: nothing built (it would be signed with the debug key).' }
$key = Read-Secret 'Key password (Enter = same as keystore)'
if ($key) { $env:MC_APP_KEY_PASSWORD = $key } else { Remove-Item Env:MC_APP_KEY_PASSWORD -ErrorAction SilentlyContinue }
$key = $null

$aab = 'build\app\outputs\bundle\prodRelease\app-prod-release.aab'
$started = Get-Date
# flutter must be on PATH; else take the SDK next to this repository (F:\Dev\flutter).
if (-not (Get-Command flutter -ErrorAction SilentlyContinue)) {
    $sdk = Join-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) 'flutter\bin'
    if (Test-Path (Join-Path $sdk 'flutter.bat')) { $env:Path = "$sdk;$env:Path" }
    else { throw 'flutter is not on PATH: add <flutter SDK>\bin to Path' }
}
try {
    # Resolve packages in this shell first: .dart_tool/package_config.json may come from
    # a shell with another view of %LOCALAPPDATA% (the Claude app redirects its children
    # to its own package folder), and then names a pub cache this shell cannot see.
    flutter pub get
    if ($LASTEXITCODE -ne 0) { throw 'flutter pub get failed' }
    flutter build appbundle --flavor prod --release
    if ($LASTEXITCODE -ne 0) {
        # Flutter 3.50 on Windows can fail its own "debug symbols stripped" check
        # after Gradle built and signed the bundle (seen in 4.3: every .so had no
        # .debug_ or .symtab section). Go on when the bundle is there (Gradle
        # leaves an up-to-date one untouched); its signer is checked below.
        # Only a bundle written by this run: an older one may be the previous release
        # (seen 2026-12-07: a failed beta.8 build went on with beta.7's bundle).
        if ((Test-Path $aab) -and (Get-Item $aab).LastWriteTime -gt $started) {
            Write-Host 'flutter reported a failure, but this run wrote the bundle; checking it below.' -ForegroundColor Yellow
        } else { throw 'appbundle build failed (run "flutter clean" if a stale bundle is in build\)' }
    }
    if (-not $SkipApk) {
        flutter build apk --flavor prod --release
        if ($LASTEXITCODE -ne 0) { throw 'apk build failed' }
    }
}
finally {
    Remove-Item Env:MC_APP_STORE_PASSWORD -ErrorAction SilentlyContinue
    Remove-Item Env:MC_APP_KEY_PASSWORD -ErrorAction SilentlyContinue
}

$apk = 'build\app\outputs\flutter-apk\app-prod-release.apk'
Write-Host ''
Write-Host "Bundle: $aab"
if (-not $SkipApk) { Write-Host "APK:    $apk" }
# Certificate of the key the published WebView app was signed with (public;
# an update must carry the same one).
$expected = '425857B3600C1B892F8D3B2A5C468BFE17C0D21F6C122433A4E11B51BE9BD230'
$line = (keytool -printcert -jarfile $aab | Select-String 'SHA256:' | Select-Object -First 1).ToString()
$got = ($line -replace '.*SHA256:\s*', '' -replace ':', '').Trim().ToUpper()
Write-Host "Signer SHA-256: $got"
if ($got -eq $expected) { Write-Host 'Matches the published app.' -ForegroundColor Green }
else { Write-Host 'DOES NOT match the published app: Play will refuse this bundle.' -ForegroundColor Red; exit 1 }

# Native libraries built by package hooks (sqlite3) and CMake (flutter_zxing) must be
# in the bundle: 1.0.0-beta.8 shipped without them (two builds ran in this folder at
# once) and every phone failed with "Couldn't resolve native function 'sqlite3_initialize'".
Add-Type -AssemblyName System.IO.Compression.FileSystem
$zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path $aab))
try { $entries = $zip.Entries | ForEach-Object FullName } finally { $zip.Dispose() }
$missing = @()
foreach ($abi in 'arm64-v8a', 'armeabi-v7a', 'x86_64') {
    foreach ($lib in 'libsqlite3.so', 'libfzx.so', 'libflutter.so', 'libapp.so') {
        if ($entries -notcontains "base/lib/$abi/$lib") { $missing += "$abi/$lib" }
    }
}
if ($missing) {
    Write-Host "Bundle is MISSING native libraries: $($missing -join ', '). Do not upload it; run flutter clean and build again." -ForegroundColor Red
    exit 1
}
Write-Host 'Native libraries present (sqlite3, zxing, flutter, app) for arm64-v8a, armeabi-v7a, x86_64.' -ForegroundColor Green
