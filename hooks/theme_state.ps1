param(
    [Parameter(Mandatory = $true)]
    [ValidateSet('PreInvocation', 'Stop')]
    [string]$Event,

    [int]$DelaySeconds = 180,

    [string]$PluginRoot = '',

    [string]$StateFile = ''
)

$ErrorActionPreference = 'SilentlyContinue'

try {
    $stdinRaw = ''
    try {
        if ([Console]::IsInputRedirected) {
            $stdinRaw = [Console]::In.ReadToEnd()
        }
    } catch {}

    $payload = $null
    if (-not [string]::IsNullOrWhiteSpace($stdinRaw)) {
        try { $payload = $stdinRaw | ConvertFrom-Json } catch {}
    }

    if ([string]::IsNullOrWhiteSpace($PluginRoot)) {
        if (-not [string]::IsNullOrWhiteSpace($env:PLUGIN_ROOT)) {
            $PluginRoot = $env:PLUGIN_ROOT
        } else {
            $PluginRoot = Split-Path -Parent $PSScriptRoot
        }
    }

    . (Join-Path $PSScriptRoot 'theme_common.ps1')

    if ([string]::IsNullOrWhiteSpace($StateFile)) {
        $StateFile = Get-WinterHearthDefaultStateFile -PluginRoot $PluginRoot
    }

    if ($Event -eq 'PreInvocation') {
        Invoke-WithWinterHearthLock -PluginRoot $PluginRoot -Action {
            $state = Read-WinterHearthState -StateFile $StateFile
            $nextSeq = $state.seq + 1
            if ($state.timerPid -gt 0) {
                Stop-WinterHearthTimer -TimerPid $state.timerPid
            }
            $changed = Set-WinterHearthThemeMode -PluginRoot $PluginRoot -Mode 'work'
            $newState = [pscustomobject]@{
                mode       = 'work'
                returnMode = 'work'
                seq        = $nextSeq
                timerPid   = 0
            }
            Write-WinterHearthState -StateFile $StateFile -State $newState
            Write-WinterHearthLog -StateFile $StateFile -Message "PreInvocation seq=$nextSeq changed=$changed cancelledPid=$($state.timerPid)"
        }
    } elseif ($Event -eq 'Stop') {
        $reason = if ($null -ne $payload -and $null -ne $payload.PSObject.Properties['terminationReason']) { [string]$payload.terminationReason } else { '' }
        $fullyIdle = if ($null -ne $payload -and $null -ne $payload.PSObject.Properties['fullyIdle']) { [string]$payload.fullyIdle } else { 'unset' }

        Invoke-WithWinterHearthLock -PluginRoot $PluginRoot -Action {
            $state = Read-WinterHearthState -StateFile $StateFile
            $nextSeq = $state.seq + 1
            if ($state.timerPid -gt 0) {
                Stop-WinterHearthTimer -TimerPid $state.timerPid
            }

            $timerScript = Join-Path $PSScriptRoot 'idle_timer.ps1'
            $argList = @(
                '-NoProfile',
                '-NonInteractive',
                '-WindowStyle', 'Hidden',
                '-ExecutionPolicy', 'Bypass',
                '-File', "`"$timerScript`"",
                '-Seq', $nextSeq,
                '-DelaySeconds', $DelaySeconds,
                '-TargetMode', 'idle',
                '-PluginRoot', "`"$PluginRoot`"",
                '-StateFile', "`"$StateFile`""
            )

            $proc = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -WindowStyle Hidden -PassThru
            $newPid = if ($null -ne $proc) { [int]$proc.Id } else { 0 }

            $newState = [pscustomobject]@{
                mode       = $state.mode
                returnMode = 'idle'
                seq        = $nextSeq
                timerPid   = $newPid
            }
            Write-WinterHearthState -StateFile $StateFile -State $newState
            Write-WinterHearthLog -StateFile $StateFile -Message "Stop seq=$nextSeq delay=${DelaySeconds}s timerPid=$newPid reason=$reason fullyIdle=$fullyIdle"
        }
    }
} catch {}

if ($Event -eq 'Stop') {
    [Console]::Out.WriteLine('{"decision":"allow"}')
} else {
    [Console]::Out.WriteLine('{}')
}
exit 0
