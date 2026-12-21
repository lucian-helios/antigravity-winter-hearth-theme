param(
    [string]$Hotkey = 'CTRL+ALT+9'
)

$ErrorActionPreference = 'Stop'
$vbsPath = Join-Path $PSScriptRoot 'poke_anastasya.vbs'
$desktop = [Environment]::GetFolderPath('Desktop')
if ([string]::IsNullOrWhiteSpace($desktop)) {
    $desktop = Join-Path $env:USERPROFILE 'Desktop'
}
$lnkPath = Join-Path $desktop '戳一戳安娜.lnk'

$wsh = New-Object -ComObject WScript.Shell
$sc = $wsh.CreateShortcut($lnkPath)
$sc.TargetPath = 'wscript.exe'
$sc.Arguments = "`"$vbsPath`""
$sc.WorkingDirectory = $PSScriptRoot
$sc.WindowStyle = 7
$sc.Hotkey = $Hotkey
$sc.Description = '戳一下安娜丝塔夏，biu 变身雪人安娜晃两下'
$sc.Save()

# Verify saved shortcut properties
$verify = $wsh.CreateShortcut($lnkPath)
Write-Host "Shortcut : $lnkPath"
Write-Host "Target   : $($verify.TargetPath) $($verify.Arguments)"
Write-Host "Hotkey   : $($verify.Hotkey)"
