param(
    [int]$DurationSeconds = 9,

    [string]$PluginRoot = '',

    [string]$StateFile = ''
)

$ErrorActionPreference = 'SilentlyContinue'

try {
    if ([string]::IsNullOrWhiteSpace($PluginRoot)) {
        $PluginRoot = Split-Path -Parent $PSScriptRoot
    }

    . (Join-Path $PSScriptRoot 'theme_common.ps1')

    if ([string]::IsNullOrWhiteSpace($StateFile)) {
        $StateFile = Get-WinterHearthDefaultStateFile -PluginRoot $PluginRoot
    }

    Invoke-WithWinterHearthLock -PluginRoot $PluginRoot -Action {
        $state = Read-WinterHearthState -StateFile $StateFile
        $nextSeq = $state.seq + 1
        if ($state.timerPid -gt 0) {
            Stop-WinterHearthTimer -TimerPid $state.timerPid
        }

        # Remember what state to revert back to once the snowman poke finishes:
        # - If already in poke mode, preserve the prior returnMode.
        # - Otherwise, return to 'idle' if she was floating (or already stopped counting down), else 'work'.
        $revertTo = if ($state.mode -eq 'poke') {
            if ($state.returnMode -eq 'work') { 'work' } else { 'idle' }
        } elseif ($state.mode -eq 'idle') {
            'idle'
        } else {
            'work'
        }

        $changed = Set-WinterHearthThemeMode -PluginRoot $PluginRoot -Mode 'poke'

        $timerScript = Join-Path $PSScriptRoot 'idle_timer.ps1'
        $argList = @(
            '-NoProfile',
            '-NonInteractive',
            '-WindowStyle', 'Hidden',
            '-ExecutionPolicy', 'Bypass',
            '-File', "`"$timerScript`"",
            '-Seq', $nextSeq,
            '-DelaySeconds', $DurationSeconds,
            '-TargetMode', $revertTo,
            '-PluginRoot', "`"$PluginRoot`"",
            '-StateFile', "`"$StateFile`""
        )

        $proc = Start-Process -FilePath 'powershell.exe' -ArgumentList $argList -WindowStyle Hidden -PassThru
        $newPid = if ($null -ne $proc) { [int]$proc.Id } else { 0 }

        $newState = [pscustomobject]@{
            mode       = 'poke'
            returnMode = $revertTo
            seq        = $nextSeq
            timerPid   = $newPid
        }
        Write-WinterHearthState -StateFile $StateFile -State $newState
        Write-WinterHearthLog -StateFile $StateFile -Message "Poke seq=$nextSeq duration=${DurationSeconds}s revertTo=$revertTo timerPid=$newPid changed=$changed"
    }
} catch {}

exit 0
