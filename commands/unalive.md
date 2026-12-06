---
description: Stop the keepalive for THIS chat only (Windows)
allowed-tools: PowerShell
---

Windows port of the `unalive` command by Adam (YesThats3DPrinted), MIT License.

Turn OFF the keepalive for THIS chat only. Run exactly this with the PowerShell tool:

    $sid = $env:CLAUDE_CODE_SESSION_ID
    $dir = Join-Path $env:USERPROFILE '.claude\keepalive-pids'
    $pidFile = Join-Path $dir "$sid.pid"
    if ($sid -and (Test-Path -LiteralPath $pidFile)) {
        New-Item -ItemType File -Force -Path (Join-Path $dir "$sid.stop") | Out-Null
        $waited = 0
        while ((Test-Path -LiteralPath $pidFile) -and $waited -lt 15) { Start-Sleep -Seconds 1; $waited++ }
        if (Test-Path -LiteralPath $pidFile) {
            Get-Content -LiteralPath $pidFile | ForEach-Object { Stop-Process -Id ([int]$_) -Force -ErrorAction SilentlyContinue }
            Remove-Item -LiteralPath $pidFile, (Join-Path $dir "$sid.stop") -Force -ErrorAction SilentlyContinue
            'OK: stopped THIS chat keepalive by force.'
        } else { 'OK: stopped THIS chat keepalive cleanly.' }
    } else { 'NONE: no keepalive is running for this chat.' }

Then tell me the result in one line. Do NOT stop other chats. Do NOT use a broad Stop-Process by name.
