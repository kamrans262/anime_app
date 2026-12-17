param([Parameter(Mandatory=$true)][string]$KitDirectory)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$source = Join-Path $KitDirectory 'flutter'
$branding = Join-Path $source 'assets/branding'
$dest = Join-Path $root 'assets/branding'
foreach ($name in @('logo.png','emblem.png','launcher.png','splash.png','splash-android12.png','adaptive-foreground.png')) {
    if (!(Test-Path (Join-Path $branding $name))) { throw "Missing brand asset: $name" }
}
foreach ($name in @('flutter_launcher_icons.yaml','flutter_native_splash.yaml')) {
    if (!(Test-Path (Join-Path $source $name))) { throw "Missing configuration: $name" }
    if (Test-Path (Join-Path $root $name)) { throw "Existing configuration: $name. Review before replacing." }
}
if (Test-Path $dest) { throw "Branding folder already exists. Review before replacing it." }
New-Item -ItemType Directory -Force (Join-Path $root 'assets') | Out-Null
Copy-Item $branding -Destination $dest -Recurse
foreach ($name in @('flutter_launcher_icons.yaml','flutter_native_splash.yaml')) {
    Copy-Item (Join-Path $source $name) -Destination $root
}
Write-Host 'Branding copied. Review pubspec asset registration and install native generator dev dependencies before generating icons.'
