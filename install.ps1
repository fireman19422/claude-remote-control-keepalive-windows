# install.ps1 - Windows port of install.sh from
# https://github.com/YesThats3DPrinted/claude-code-keep-alive-remote-control
# Copyright (c) 2026 Adam (YesThats3DPrinted), MIT License.
# Only copies files into ~\.claude; nothing is started.
$ErrorActionPreference = 'Stop'
$src  = Split-Path -Parent $MyInvocation.MyCommand.Path
$dest = Join-Path $env:USERPROFILE '.claude'
New-Item -ItemType Directory -Force -Path (Join-Path $dest 'commands') | Out-Null
Copy-Item -LiteralPath (Join-Path $src 'remote-control-keepalive.ps1') -Destination $dest -Force
foreach ($n in 'keepalive', 'unalive', 'unalive-all') {
    Copy-Item -LiteralPath (Join-Path $src "commands\$n.md") -Destination (Join-Path $dest 'commands') -Force
}
Write-Output "Installed into $dest"
Write-Output "Next: open a chat and type  /keepalive   (/unalive stops this chat, /unalive-all stops all)"
