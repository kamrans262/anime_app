[CmdletBinding()]
param(
    [string]$ZipPath,
    [string]$KitDirectory,
    [string]$LaravelDirectory,
    [switch]$GenerateNative
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$temp = $null
try {
    if ($ZipPath) {
        $temp = Join-Path ([IO.Path]::GetTempPath()) ('donghua-brand-' + [guid]::NewGuid())
        Expand-Archive -LiteralPath $ZipPath -DestinationPath $temp
        $KitDirectory = Join-Path $temp 'Donghua4All_Brand_Kit'
    }
    if (!$KitDirectory) { throw 'Specify -ZipPath or -KitDirectory.' }
    $source = Join-Path $KitDirectory 'flutter'
    $branding = Join-Path $source 'assets/branding'
    $required = @('logo.png','emblem.png','launcher.png','splash.png','splash-android12.png','adaptive-foreground.png','adaptive-monochrome.png')
    foreach ($name in $required) {
        if (!(Test-Path -LiteralPath (Join-Path $branding $name) -PathType Leaf)) {
            throw "Missing brand asset: $name"
        }
    }
    $dest = Join-Path $root 'assets/branding'
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
    # Explicitly requested import replaces brand assets, not source code.
    Copy-Item (Join-Path $branding '*') -Destination $dest -Recurse -Force
    foreach ($name in @('flutter_launcher_icons.yaml','flutter_native_splash.yaml')) {
        Copy-Item (Join-Path $source $name) -Destination $root -Force
    }
    $android = Join-Path $KitDirectory 'platform/android/res'
    if (Test-Path $android) {
        Copy-Item (Join-Path $android '*') -Destination (Join-Path $root 'android/app/src/main/res') -Recurse -Force
    }
    $foreground = Join-Path $root 'android/app/src/main/res/drawable-nodpi'
    New-Item -ItemType Directory -Force -Path $foreground | Out-Null
    Copy-Item (Join-Path $branding 'splash-android12.png') -Destination (Join-Path $foreground 'brand_foreground.png') -Force
    Copy-Item (Join-Path $branding 'splash.png') -Destination (Join-Path $foreground 'brand_splash.png') -Force
    if ($LaravelDirectory) {
        if (!(Test-Path (Join-Path $LaravelDirectory 'artisan'))) { throw 'LaravelDirectory is not a Laravel checkout.' }
        $webDest = Join-Path $LaravelDirectory 'public/brand'
        New-Item -ItemType Directory -Force -Path $webDest | Out-Null
        Copy-Item (Join-Path $KitDirectory 'website/public/brand/*') -Destination $webDest -Recurse -Force
        Write-Host 'Website artwork copied; review the kit header example before replacing Blade markup.'
    }
    if ($GenerateNative) {
        Push-Location $root
        try {
            flutter pub add --dev flutter_launcher_icons flutter_native_splash
            if ($LASTEXITCODE -ne 0) { throw 'Package installation failed.' }
            dart run flutter_launcher_icons
            if ($LASTEXITCODE -ne 0) { throw 'Launcher generation failed.' }
            dart run flutter_native_splash:create
            if ($LASTEXITCODE -ne 0) { throw 'Splash generation failed.' }
        } finally { Pop-Location }
    }
    Write-Host 'Branding imported. Review git status and commit generated assets.'
} finally {
    if ($temp -and (Test-Path $temp)) { Remove-Item -LiteralPath $temp -Recurse -Force }
}
