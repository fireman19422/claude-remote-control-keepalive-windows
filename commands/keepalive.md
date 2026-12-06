---
description: Keep THIS chat on Remote Control - pin it so it never idle-disconnects (Windows)
allowed-tools: PowerShell
---

Windows port of the `keepalive` command by Adam (YesThats3DPrinted), MIT License.

Pin this chat so its Remote Control connection stays up. Do exactly this, nothing more:

1. If you have ALREADY started the keepalive earlier in THIS chat, do not start a second one. Say it is still active and stop.

2. Otherwise start it as a BACKGROUND task. Background is essential: it is what makes the desktop app skip the idle pause. With the PowerShell tool and run_in_background = true, run:

   powershell -NoProfile -ExecutionPolicy Bypass -File "$env:USERPROFILE\.claude\remote-control-keepalive.ps1" -SessionId "$env:CLAUDE_CODE_SESSION_ID"

   It only sleeps and prints a heartbeat: zero model tokens, near-zero CPU.

3. Confirm in one line, for example: "Keepalive on - this chat stays on Remote Control. Stop it with: unalive"

Do not modify any files. Do not change Remote Control settings. Do not do anything else.
