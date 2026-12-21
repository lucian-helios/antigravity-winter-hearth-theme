param(
    [Parameter(Mandatory = $true)]
    [int64]$Seq,

    [int]$DelaySeconds = 180,

    [ValidateSet('work', 'idle')]
    [string]$TargetMode = 'idle',

    [Parameter(Mandatory = $true)]
    [string]$PluginRoot,

    [Parameter(Mandatory = $true)]
    [string]$StateFile
)

$ErrorActionPreference = 'SilentlyContinue'

try {
    . (Join-Path $PSScriptRoot 'theme_common.ps1')
    Write-WinterHearthLog -StateFile $StateFile -Message "TimerStart seq=$Seq pid=$PID delay=${DelaySeconds}s target=$TargetMode"

    if ($DelaySeconds -gt 0) {
        Start-Sleep -Seconds $DelaySeconds
    }

    Invoke-WithWinterHearthLock -PluginRoot $PluginRoot -Action {
        $state = Read-WinterHearthState -StateFile $StateFile
        if ($state.seq -eq $Seq) {
            $changed = Set-WinterHearthThemeMode -PluginRoot $PluginRoot -Mode $TargetMode
            $newState = [pscustomobject]@{
                mode       = $TargetMode
                returnMode = $TargetMode
                seq        = $state.seq
                timerPid   = 0
            }
            Write-WinterHearthState -StateFile $StateFile -State $newState
            Write-WinterHearthLog -StateFile $StateFile -Message "TimerFired seq=$Seq switched=$TargetMode changed=$changed"
        } else {
            Write-WinterHearthLog -StateFile $StateFile -Message "TimerStale seq=$Seq currentSeq=$($state.seq)"
        }
    }
} catch {}

exit 0
