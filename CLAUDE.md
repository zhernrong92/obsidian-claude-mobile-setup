# CLAUDE.md

Context for Claude Code when working in this repository.

## What this repo is

A setup guide and supporting scripts for accessing an Obsidian vault and Claude Code remotely from an iPhone. The stack: Windows PC + WSL2 + tmux + Tailscale + Termius + OneDrive sync.

## Files

| File | Purpose |
|---|---|
| `README.md` | Main setup guide — the primary doc to keep updated |
| `update-wsl-proxy.ps1` | PowerShell script to fix WSL port proxy after reboot |
| `CLAUDE.md` | This file |

## How to update this repo

When the user asks to update the setup guide:
- Edit `README.md` directly
- Keep the structure: Prerequisites → Architecture → Tools → Aliases → Workflow → Checklists → Risks → Troubleshooting → Tips
- The vault path used is: `/mnt/c/Users/<your-username>/OneDrive/Documents/claude/vault` (update to match actual Windows username)
- SSH port is 2222 (not default 22)
- tmux session name is `claude`

## User context

- Windows 11 + WSL2 (Ubuntu)
- iPhone with Termius and Obsidian
- Uses Tailscale for private networking (no open ports on router)
- Uses OneDrive + Remotely Save plugin for vault sync
- Claude Pro subscription (no separate API key for Claude Code)
