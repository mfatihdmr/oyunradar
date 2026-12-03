#Requires -Version 5.1
# Builds/runs OyunRadar with the production dart-defines filled in.
# The RAWG proxy token is read from ..\proxy\.dev.vars so no secret lives here.
#
#   .\tool\release.ps1              -> flutter run --release (phone must be connected)
#   .\tool\release.ps1 -Mode apk    -> build\app\outputs\flutter-apk\app-release.apk
#   .\tool\release.ps1 -Mode aab    -> build\app\outputs\bundle\release\app-release.aab
param(
  [ValidateSet('run', 'apk', 'aab')]
  [string]$Mode = 'run',
  [switch]$Debug
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$devVars = Join-Path $root '..\proxy\.dev.vars'
$tokenLine = Get-Content $devVars | Where-Object { $_ -match '^PROXY_TOKEN=' } | Select-Object -First 1
if (-not $tokenLine) { throw "PROXY_TOKEN not found in $devVars" }
$token = ($tokenLine -replace '^PROXY_TOKEN=', '').Trim().Trim('"')

$admobAppId = 'ca-app-pub-5777209798968153~4371893103'
$defines = @(
  "--dart-define=RAWG_BASE_URL=https://oyunradar-rawg-proxy.fademstudio.workers.dev/api",
  "--dart-define=RAWG_PROXY_TOKEN=$token",
  "--dart-define=ADMOB_APP_ID=$admobAppId",
  "--dart-define=ADMOB_BANNER=ca-app-pub-5777209798968153/8119566427",
  "--dart-define=ADMOB_INLINE=ca-app-pub-5777209798968153/3051072577",
  "--dart-define=ADMOB_INTERSTITIAL=ca-app-pub-5777209798968153/1737990901",
  "--dart-define=SUPPORT_EMAIL=muhammetfatihdemr@gmail.com",
  "--dart-define=PRIVACY_POLICY_URL=https://mfatihdmr.github.io/oyunradar/privacy-policy.html",
  "--dart-define=TERMS_URL=https://mfatihdmr.github.io/oyunradar/terms.html",
  "--dart-define=PLAY_STORE_ID=com.fademstudio.oyunradar"
)
$releaseFlag = @()
if (-not $Debug) { $releaseFlag += '--release' }
$gradleProp = @("-PADMOB_APP_ID=$admobAppId")

if ($env:OYUNRADAR_DEBUG_ARGS -eq '1') {
  $all = @($releaseFlag) + $defines + $gradleProp
  $all | ForEach-Object { Write-Host "ARG: [$_]" }
}

Push-Location $root
try {
  switch ($Mode) {
    'run' { flutter run @releaseFlag @defines @gradleProp }
    'apk' { flutter build apk @releaseFlag @defines @gradleProp }
    'aab' { flutter build appbundle @releaseFlag @defines @gradleProp }
  }
} finally {
  Pop-Location
}
