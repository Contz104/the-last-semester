# Runs all automated test suites in a clean English/English environment,
# then restores the player's own settings.json (language & audio preferences untouched).
# Usage: powershell -ExecutionPolicy Bypass -File scripts/utilities/run_all_tests.ps1

$godot = "D:\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe"
$proj = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$settingsPath = Join-Path $env:APPDATA "Godot\app_userdata\The Last Semester\settings.json"
$backupPath = "$settingsPath.testbackup"

$hadSettings = Test-Path $settingsPath
if ($hadSettings) {
    Copy-Item $settingsPath $backupPath -Force
    $j = Get-Content $settingsPath -Raw | ConvertFrom-Json
    $j.ui_language = "en"
    $j.dialogue_language = "en"
    $j | ConvertTo-Json | Set-Content $settingsPath -Encoding UTF8
}

$allOk = $true
try {
    $tests = Get-ChildItem "$proj\scripts\utilities\test_*.gd" | Sort-Object Name
    foreach ($t in $tests) {
        $out = & $godot --headless --path $proj --script "res://scripts/utilities/$($t.Name)" 2>&1
        $code = $LASTEXITCODE
        $summary = ($out | Select-String -Pattern "SUMMARY" | Select-Object -Last 1)
        if ($code -ne 0) {
            $allOk = $false
            Write-Host "[FAIL] $($t.Name) -> $summary"
            $out | Select-String -Pattern "\[FAIL\]|SCRIPT ERROR" | ForEach-Object { Write-Host "   $_" }
        } else {
            Write-Host "[OK]   $($t.Name) -> $summary"
        }
    }
    Write-Host "TOTAL SUITES: $($tests.Count), ALL_OK=$allOk"
}
finally {
    if ($hadSettings) {
        Move-Item $backupPath $settingsPath -Force
        Write-Host "Restored player settings.json"
    }
}
if (-not $allOk) { exit 1 }
