param(
    [switch]$WithHotkey,

    [string]$Hotkey = 'CTRL+ALT+9',

    [switch]$DisableHooks
)

$ErrorActionPreference = 'Stop'

$sourceDir = $PSScriptRoot
$pluginsRoot = Join-Path $env:USERPROFILE '.gemini\config\plugins'
$targetDir = Join-Path $pluginsRoot 'winter-hearth-theme'

Write-Host '=== Installing winter-hearth-theme (冬日暖雪主题 v1.8.0) ===' -ForegroundColor Cyan

New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
foreach ($sub in @('assets', 'themes', 'hooks')) {
    New-Item -ItemType Directory -Path (Join-Path $targetDir $sub) -Force | Out-Null
}

Copy-Item (Join-Path $sourceDir 'plugin.json') $targetDir -Force
Copy-Item (Join-Path $sourceDir 'hooks.json')  $targetDir -Force
Copy-Item (Join-Path $sourceDir 'assets\*.svg')  (Join-Path $targetDir 'assets') -Force
Copy-Item (Join-Path $sourceDir 'themes\*.json') (Join-Path $targetDir 'themes') -Force
Copy-Item (Join-Path $sourceDir 'hooks\*.ps1')   (Join-Path $targetDir 'hooks')  -Force
Copy-Item (Join-Path $sourceDir 'hooks\*.vbs')   (Join-Path $targetDir 'hooks')  -Force

if ($DisableHooks) {
    $hooksPath = Join-Path $targetDir 'hooks.json'
    $hooksJson = Get-Content -Raw -Encoding UTF8 $hooksPath | ConvertFrom-Json
    $hooksJson.'winter-hearth-activity-state' | Add-Member -NotePropertyName 'enabled' -NotePropertyValue $false -Force
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($hooksPath, ($hooksJson | ConvertTo-Json -Depth 10), $utf8NoBom)
    Write-Host '  [OK] Lifecycle hooks disabled as requested.' -ForegroundColor Yellow
}

if ($WithHotkey) {
    $setupScript = Join-Path $targetDir 'hooks\setup_shortcut.ps1'
    & $setupScript -Hotkey $Hotkey
}

Write-Host ''
Write-Host "Installed successfully to: $targetDir" -ForegroundColor Green
Write-Host 'Next steps in Antigravity:'
Write-Host '  1. Open Settings > Appearance > Preset and select "冬日暖雪".'
Write-Host '  2. If the 3-minute idle hook does not activate immediately, toggle the plugin off/on in Plugins or restart Antigravity once.'
if (-not $WithHotkey) {
    Write-Host "  3. Optional: Run 'powershell -ExecutionPolicy Bypass -File install.ps1 -WithHotkey' to bind the global $Hotkey Snowman poke shortcut."
}
