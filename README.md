# Claude Remote Control keepalive for Windows

Keeps a Claude desktop app chat connected to Remote Control (your phone, claude.ai) by running a tiny background task in that chat. The app does not pause a chat that has an active background task, so the chat stays in your Remote Control list.

This is a PowerShell port of [claude-code-keep-alive-remote-control](https://github.com/YesThats3DPrinted/claude-code-keep-alive-remote-control) by Adam (YesThats3DPrinted), MIT License. The idea and design are his; this repo only translates the scripts to Windows PowerShell 5.1. His original was built and tested on macOS.

Unofficial workaround. Not affiliated with Anthropic.

## What it does

- `/keepalive` pins the current chat: a background loop that sleeps and prints a heartbeat every 10 minutes. Zero model tokens.
- `/unalive` stops it for this chat. `/unalive-all` stops it for every chat.
- It exits by itself when the chat closes, is archived, or the app quits.

## Install

    powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1

It only copies four files into `%USERPROFILE%\.claude` (the script and three command files). Nothing starts until you type `/keepalive` in a chat.

## Tested

Windows 11 laptop, PC locked with Win+L for about 7.5 hours overnight, plugged in. The chat stayed reachable from a phone the whole time. The keepalive used about 0.1% of one CPU core (37 CPU-seconds in 7.5 hours) and about 91 MB RAM.

Not tested: a control night without the keepalive (the chat may also have stayed up without it), sleeping or hibernating laptops, and running on battery.

## Known limits

- It cannot stop the app's automatic update restart, which closes every Remote Control connection (see Anthropic issues #111193 and #92207).
- If Windows sleeps, nothing runs. Set sleep to Never while plugged in.
- Each pinned chat keeps its Claude engine loaded, about 100 MB per chat.

## Differences from the Mac original

- PowerShell instead of Bash.
- A stop file (`<session-id>.stop`) replaces the kill signal, because PowerShell cannot trap one. `/unalive` force-stops after 15 seconds if the stop file is ignored.
- The owning chat is found by walking up the process tree to the nearest `claude.exe`.

## License

MIT. Original work copyright (c) 2026 Adam (YesThats3DPrinted); Windows port copyright (c) 2026 fireman19422. See LICENSE.
