# Shared helpers for winter-hearth-theme working / idle-floating / snowman-poke state switching.

function Get-WinterHearthMutexName {
    param([Parameter(Mandatory = $true)][string]$PluginRoot)
    $norm = $PluginRoot.TrimEnd('\', '/').ToLowerInvariant()
    $sha = [System.Security.Cryptography.SHA256]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($norm)
        $hash = $sha.ComputeHash($bytes)
        $hex = ([System.BitConverter]::ToString($hash) -replace '-', '').Substring(0, 16)
        return "Local\WinterHearthThemeState_$hex"
    } finally {
        $sha.Dispose()
    }
}

function Get-WinterHearthDefaultStateFile {
    param([Parameter(Mandatory = $true)][string]$PluginRoot)
    if (-not [string]::IsNullOrWhiteSpace($env:PLUGIN_DATA)) {
        return (Join-Path $env:PLUGIN_DATA 'activity-state.json')
    }
    $dirName = Split-Path -Leaf $PluginRoot.TrimEnd('\', '/')
    if (-not [string]::IsNullOrWhiteSpace($env:USERPROFILE) -and -not [string]::IsNullOrWhiteSpace($dirName)) {
        return (Join-Path $env:USERPROFILE ".gemini\antigravity\plugin_data\$dirName\activity-state.json")
    }
    return (Join-Path (Join-Path $PluginRoot 'hooks\.state') 'activity-state.json')
}

function Invoke-WithWinterHearthLock {
    param(
        [Parameter(Mandatory = $true)][string]$PluginRoot,
        [Parameter(Mandatory = $true)][scriptblock]$Action,
        [int]$TimeoutMs = 2000
    )
    $mutexName = Get-WinterHearthMutexName -PluginRoot $PluginRoot
    $mutex = New-Object System.Threading.Mutex($false, $mutexName)
    $acquired = $false
    try {
        try {
            $acquired = $mutex.WaitOne($TimeoutMs)
        } catch [System.Threading.AbandonedMutexException] {
            $acquired = $true
        }
        if ($acquired) {
            & $Action
        }
    } finally {
        if ($acquired) {
            try { $mutex.ReleaseMutex() } catch {}
        }
        $mutex.Dispose()
    }
}

function Write-WinterHearthLog {
    param(
        [Parameter(Mandatory = $true)][string]$StateFile,
        [Parameter(Mandatory = $true)][string]$Message
    )
    try {
        $dir = Split-Path -Parent $StateFile
        if ($dir -and -not (Test-Path -LiteralPath $dir)) {
            [void](New-Item -ItemType Directory -Path $dir -Force)
        }
        $logFile = Join-Path $dir 'hook.log'
        $ts = (Get-Date).ToString('yyyy-MM-dd HH:mm:ss.fff')
        $line = "[$ts] $Message"
        $lines = New-Object System.Collections.Generic.List[string]
        if (Test-Path -LiteralPath $logFile) {
            $existing = [System.IO.File]::ReadAllLines($logFile, [System.Text.Encoding]::UTF8)
            $start = [Math]::Max(0, $existing.Length - 39)
            for ($i = $start; $i -lt $existing.Length; $i++) {
                $lines.Add($existing[$i])
            }
        }
        $lines.Add($line)
        $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
        [System.IO.File]::WriteAllLines($logFile, $lines.ToArray(), $utf8NoBom)
    } catch {}
}

function Read-WinterHearthState {
    param([Parameter(Mandatory = $true)][string]$StateFile)
    if (Test-Path -LiteralPath $StateFile) {
        try {
            $raw = [System.IO.File]::ReadAllText($StateFile, [System.Text.Encoding]::UTF8)
            $obj = $raw | ConvertFrom-Json
            return [pscustomobject]@{
                mode       = if ($obj.mode) { [string]$obj.mode } else { 'work' }
                returnMode = if ($obj.returnMode) { [string]$obj.returnMode } else { 'idle' }
                seq        = if ($null -ne $obj.seq) { [int64]$obj.seq } else { [int64]0 }
                timerPid   = if ($null -ne $obj.timerPid) { [int]$obj.timerPid } else { 0 }
            }
        } catch {}
    }
    return [pscustomobject]@{
        mode       = 'work'
        returnMode = 'idle'
        seq        = [int64]0
        timerPid   = 0
    }
}

function Write-WinterHearthState {
    param(
        [Parameter(Mandatory = $true)][string]$StateFile,
        [Parameter(Mandatory = $true)][pscustomobject]$State
    )
    $dir = Split-Path -Parent $StateFile
    if ($dir -and -not (Test-Path -LiteralPath $dir)) {
        [void](New-Item -ItemType Directory -Path $dir -Force)
    }
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)
    $json = $State | ConvertTo-Json -Compress
    [System.IO.File]::WriteAllText($StateFile, $json, $utf8NoBom)
}

function Stop-WinterHearthTimer {
    param([int]$TimerPid)
    if ($TimerPid -le 0) { return }
    try {
        $proc = Get-Process -Id $TimerPid -ErrorAction SilentlyContinue
        if ($null -ne $proc -and $proc.ProcessName -match '^powershell') {
            Stop-Process -Id $TimerPid -Force -ErrorAction SilentlyContinue
        }
    } catch {}
}

function Set-WinterHearthThemeMode {
    param(
        [Parameter(Mandatory = $true)][string]$PluginRoot,
        [Parameter(Mandatory = $true)][ValidateSet('work', 'idle', 'poke')][string]$Mode
    )
    $themesDir = Join-Path $PluginRoot 'themes'
    $utf8NoBom = New-Object System.Text.UTF8Encoding($false)

    $targets = @(
        @{ File = (Join-Path $themesDir 'winter-hearth-dark.json');  Variant = 'dark'  },
        @{ File = (Join-Path $themesDir 'winter-hearth-light.json'); Variant = 'light' }
    )

    $suffix = switch ($Mode) {
        'idle' { '-idle' }
        'poke' { '-poke' }
        default { '' }
    }

    $changedCount = 0
    foreach ($t in $targets) {
        $path = $t.File
        if (-not (Test-Path -LiteralPath $path)) { continue }
        $v = $t.Variant
        $orig = [System.IO.File]::ReadAllText($path, [System.Text.Encoding]::UTF8)

        $homeTarget = "assets/home-$v$suffix.svg"
        $colTarget  = "assets/chat-column-$v$suffix.svg"

        $updated = [regex]::Replace($orig, "assets/home-$v(?:-(?:idle|poke))?\.svg", $homeTarget)
        $updated = [regex]::Replace($updated, "assets/chat-column-$v(?:-(?:idle|poke))?\.svg", $colTarget)

        if ($updated -cne $orig) {
            [System.IO.File]::WriteAllText($path, $updated, $utf8NoBom)
            $changedCount++
        }
    }
    return $changedCount
}
