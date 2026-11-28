# Installs the council skill for Claude Code (Windows).
# Usage, from the repo folder:  powershell -ExecutionPolicy Bypass -File .\install.ps1
$ErrorActionPreference = 'Stop'
$src  = Join-Path $PSScriptRoot 'skills\council'
$dest = Join-Path $HOME '.claude\skills\council'
New-Item -ItemType Directory -Force $dest | Out-Null
Copy-Item -Path (Join-Path $src '*') -Destination $dest -Recurse -Force
Write-Host "Installed in $dest"
Write-Host "Now check the council with:  bash ~/.claude/skills/council/ask.sh --check"
