$ErrorActionPreference = 'Stop'
Set-Location (Split-Path -Parent $PSScriptRoot)
$report = Join-Path (Get-Location) 'phase1-audit.txt'
"Phase 1 audit $(Get-Date -Format o)" | Set-Content $report
$failed = $false
function Run-Check([string]$Name, [scriptblock]$Command) {
    Write-Host "`n=== $Name ==="
    "`n=== $Name ===" | Add-Content $report
    & $Command 2>&1 | Tee-Object -FilePath $report -Append
    if ($LASTEXITCODE -ne 0) {
        "FAILED: $LASTEXITCODE" | Add-Content $report
        $script:failed = $true
    }
}
Run-Check 'Flutter SDK' { flutter --version }
Run-Check 'Flutter doctor' { flutter doctor -v }
Run-Check 'Devices' { flutter devices }
Run-Check 'Dependencies' { flutter pub get }
Run-Check 'Analyzer' { flutter analyze }
Run-Check 'Tests' { flutter test }
try {
    $base = 'https://lively-azure-snail-57.hostingersite.com/api/v1'
    $status = Invoke-RestMethod "$base/status" -TimeoutSec 20
    if ($status.data.status -ne 'ok' -or $status.data.api_version -ne 'v1') {
        throw 'Unexpected API status.'
    }
    $home = Invoke-RestMethod "$base/home" -TimeoutSec 20
    foreach ($key in @('featured', 'latest', 'recent')) {
        if ($null -eq $home.data.PSObject.Properties[$key]) { throw "Missing home field: $key" }
    }
    'API status and home envelope: OK' | Add-Content $report
} catch {
    "API check FAILED: $($_.Exception.Message)" | Add-Content $report
    $failed = $true
}
Write-Host "Audit saved to $report (local only; review before sharing)."
if ($failed) { exit 1 }
