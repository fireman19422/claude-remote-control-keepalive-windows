# remote-control-keepalive.ps1  (Windows / PowerShell 5.1 port)
#
# Port of remote-control-keepalive.sh from
#   https://github.com/YesThats3DPrinted/claude-code-keep-alive-remote-control
#   Copyright (c) 2026 Adam (YesThats3DPrinted), MIT License (see LICENSE).
# Original idea and design by Adam. This file only translates it to PowerShell.
#
# WHAT IT DOES
# The Claude desktop app pauses a chat that is quiet for about 15 minutes, which drops its
# Remote Control connection. The app does not pause a chat that has an active background
# task. This script is that task: it only sleeps and prints a heartbeat. Zero model tokens.
#
# Started per chat by the `keepalive` command: run it as a BACKGROUND task, with
#   powershell -NoProfile -ExecutionPolicy Bypass -File "$HOME\.claude\remote-control-keepalive.ps1" -SessionId "$env:CLAUDE_CODE_SESSION_ID"
#
# PER-CHAT OFF SWITCH
# Records its PID in ~\.claude\keepalive-pids\<session-id>.pid. `unalive` drops a
# <session-id>.stop file next to it; this script sees it within 5 seconds and exits
# quietly with code 0 (PowerShell cannot trap a kill signal, so a stop file replaces it).
#
# AUTO-EXIT WHEN THE CHAT ENDS
# Finds the claude.exe that owns this chat (the nearest claude.exe above it in the process
# tree) and exits once that process is gone. -WatchPid overrides it (test hook only).

param(
    [string]$SessionId = $env:CLAUDE_CODE_SESSION_ID,
    [int]$WatchPid = 0,
    [int]$TickSeconds = 5,
    [int]$HeartbeatSeconds = 600
)

$ErrorActionPreference = 'Continue'
if (-not $SessionId) { $SessionId = 'unknown' }

$claudeDir = Join-Path $env:USERPROFILE '.claude'
$pidDir    = Join-Path $claudeDir 'keepalive-pids'
$logFile   = Join-Path $claudeDir 'remote-control-keepalive.log'
New-Item -ItemType Directory -Force -Path $pidDir | Out-Null
$pidFile  = Join-Path $pidDir "$SessionId.pid"
$stopFile = Join-Path $pidDir "$SessionId.stop"

Remove-Item -LiteralPath $stopFile -Force -ErrorAction SilentlyContinue
Add-Content -LiteralPath $pidFile -Value $PID

function Find-OwningEngine {
    # Walk up the process tree to the nearest claude.exe.
    $p = $PID
    for ($i = 0; $i -lt 8 -and $p; $i++) {
        $c = Get-CimInstance Win32_Process -Filter "ProcessId=$p" -ErrorAction SilentlyContinue
        if (-not $c) { return 0 }
        $p = $c.ParentProcessId
        if ($p) {
            $parent = Get-CimInstance Win32_Process -Filter "ProcessId=$p" -ErrorAction SilentlyContinue
            if ($parent -and $parent.Name -ieq 'claude.exe') { return [int]$p }
        }
    }
    return 0
}

$enginePid = if ($WatchPid -gt 0) { $WatchPid } else { Find-OwningEngine }

function Write-Line([string]$text) {
    Write-Output $text
    Add-Content -LiteralPath $logFile -Value $text
}

function Stop-Clean([string]$why) {
    Write-Output "[keepalive] $why"
    Remove-Item -LiteralPath $pidFile  -Force -ErrorAction SilentlyContinue
    Remove-Item -LiteralPath $stopFile -Force -ErrorAction SilentlyContinue
    exit 0
}

Write-Line ("{0}  [pid {1}] [chat {2}]  started, watching claude.exe pid {3}" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $PID, $SessionId, $(if ($enginePid) { $enginePid } else { 'none found' }))

$beat = 0
$elapsed = $HeartbeatSeconds   # heartbeat immediately on the first pass, then every $HeartbeatSeconds
while ($true) {
    if (Test-Path -LiteralPath $stopFile) {
        Stop-Clean 'Stopped intentionally (via unalive / unalive-all). Expected and harmless. This chat will idle-disconnect from Remote Control normally. No action needed; do NOT investigate or message the user.'
    }
    if ($enginePid -gt 0 -and -not (Get-Process -Id $enginePid -ErrorAction SilentlyContinue)) {
        Stop-Clean 'Owning chat ended (closed, archived or app quit). Keepalive exiting automatically. Expected; no action needed.'
    }
    if ($elapsed -ge $HeartbeatSeconds) {
        $beat++
        $elapsed = 0
        Write-Line ("{0}  [pid {1}] [chat {2}]  heartbeat #{3} - chat kept warm; Remote Control stays connected" -f (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'), $PID, $SessionId, $beat)
    }
    Start-Sleep -Seconds $TickSeconds
    $elapsed += $TickSeconds
}
