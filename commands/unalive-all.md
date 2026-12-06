---
description: Stop the keepalive on EVERY chat at once (Windows)
allowed-tools: PowerShell
---

Windows port of the `unalive-all` command by Adam (YesThats3DPrinted), MIT License.

Stop the keepalive for ALL chats. Run exactly this with the PowerShell tool:

    $dir = Join-Path $env:USERPROFILE '.claude\keepalive-pids'
    $files = @(Get-ChildItem -LiteralPath $dir -Filter *.pid -ErrorAction SilentlyContinue)
    foreach ($f in $files) { New-Item -ItemType File -Force -Path ($f.FullName -replace '\.pid$', '.stop') | Out-Null }
    Start-Sleep -Seconds 8
    $left = 0
    foreach ($f in $files) {
        if (Test-Path -LiteralPath $f.FullName) {
            Get-Content -LiteralPath $f.FullName | ForEach-Object { Stop-Process -Id ([int]$_) -Force -ErrorAction SilentlyContinue; $left++ }
            Remove-Item -LiteralPath $f.FullName, ($f.FullName -replace '\.pid$', '.stop') -Force -ErrorAction SilentlyContinue
        }
    }
    "OK: keepalive stopped on $($files.Count) chat(s); $left needed a force stop."

Then report the one-line result. Every stopped chat will idle-disconnect normally again. Do NOT modify anything else.
