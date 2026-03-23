# Obsidian + Claude Code Mobile Setup

Access your Obsidian vault and Claude Code from iPhone using a persistent session on your Windows PC.

---

## Problem Statement

Claude Code runs only on desktop — there is no native mobile support. But most note-taking and quick edits happen on the go. The goal: capture notes on iPhone via Obsidian, and use Claude Code running on your Windows PC to process and update those notes — accessible from anywhere.

---

## Prerequisites

| Item | Notes |
|---|---|
| Windows PC with WSL2 (Ubuntu) | WSL2 specifically — not WSL1 |
| Claude Code installed in WSL | `npm install -g @anthropic-ai/claude-code` |
| tmux installed in WSL | `sudo apt install tmux` |
| Tailscale installed on PC and iPhone | [tailscale.com](https://tailscale.com) — free tier is enough |
| Termius app on iPhone | SSH client — free tier works |
| Obsidian on iPhone and PC | [obsidian.md](https://obsidian.md) |
| Remotely Save plugin in Obsidian | Syncs vault to OneDrive on both devices |
| OneDrive set up and syncing | Vault folder must be inside OneDrive |

---

## Architecture

```
iPhone (Obsidian + Termius)
    │
    ├── sync ──────────────► OneDrive (Vault sync)
    │                              │
    │                              └── reads ──► Windows PC (WSL2 + tmux)
    │                                                    │
    └── SSH via Tailscale ──────────────────────────────►│
                                                         └── Claude Code (reads/writes vault)
```

---

## Tools and Purpose

| Tool | Purpose |
|---|---|
| WSL2 (Ubuntu) | Runs Linux on Windows. Hosts Claude Code and tmux. |
| tmux | Keeps Claude session alive when disconnected. The "always-on channel". |
| Tailscale | Private encrypted network between PC and iPhone. No port forwarding needed. |
| Termius (iOS) | SSH client on iPhone. Connects to the WSL tmux session remotely. |
| Remotely Save | Obsidian plugin that syncs vault to OneDrive on both PC and iPhone. |
| Claude Code | AI agent that reads and writes vault markdown files directly. |

---

## All Aliases

Add all at once to `~/.bashrc`, then run `source ~/.bashrc` to apply.

```bash
alias vault="cd /mnt/c/Users/<your-username>/OneDrive/Documents/claude/vault"
alias start-claude="vault && tmux new -s claude"
alias tc="tmux attach -t claude"
alias sshstart="sudo service ssh start"
```

> Update the `vault` path to match your actual OneDrive vault location.

From now on:
- `tc` from Termius = instantly in Claude session
- `start-claude` after reboot = one command to get everything running
- `sshstart` = start SSH service quickly

---

## Daily Workflow

### On the go

1. Open Obsidian on iPhone — capture notes freely
2. Remotely Save syncs to OneDrive automatically on close
3. Open Termius → connect to PC via Tailscale IP
4. Type `tc` — instantly attached to Claude session
5. Ask Claude to process your latest notes
6. Detach with `Ctrl+b d` — session stays alive, close Termius

### At your desk

1. Open WSL terminal on PC
2. Run `sshstart` to ensure SSH is running
3. Run `start-claude` — navigates to vault and creates tmux session
4. Run `claude` to start Claude Code inside tmux
5. Detach with `Ctrl+b d` when leaving your desk

### Using Claude to update notes

1. Capture rough notes on iPhone Obsidian
2. OneDrive syncs changes to PC vault folder
3. SSH in via Termius → type `tc`
4. Tell Claude: *"Clean up my latest note and add backlinks"*
5. Claude edits the markdown file directly in your vault
6. OneDrive syncs changes back to iPhone Obsidian

---

## After Reboot Checklist

Your PC restarted — do these in order before leaving the house.

- [ ] Open WSL terminal
- [ ] Run `sshstart` — starts SSH service
- [ ] Run `update-wsl-proxy.ps1` in PowerShell (Admin) to fix WSL IP
- [ ] Run `start-claude` — navigates to vault, creates tmux session
- [ ] Run `claude` inside tmux to start Claude Code
- [ ] Run quick health check to confirm everything is working
- [ ] Detach with `Ctrl+b d` — you're good to go

### Port proxy update script (PowerShell Admin)

The file `update-wsl-proxy.ps1` is included in this repo. Run it after every reboot:

```powershell
$wslIP = (wsl hostname -I).Trim().Split()[0]
netsh interface portproxy delete v4tov4 listenport=2222 listenaddress=0.0.0.0
netsh interface portproxy add v4tov4 listenport=2222 listenaddress=0.0.0.0 connectport=2222 connectaddress=$wslIP
Write-Host "Port proxy updated to WSL IP: $wslIP"
```

To automate: add this script as a Windows startup task in Task Scheduler (trigger: at log on, action: run PowerShell as admin).

---

## Quick Health Check

Run these before leaving the house to confirm the full stack is working.

| Check | Command |
|---|---|
| SSH listening on 2222 | `sudo ss -tlnp \| grep 2222` (in WSL) |
| tmux session alive | `tmux ls` (in WSL) |
| WSL IP for port proxy | `hostname -I` (in WSL) |
| Tailscale connected | `tailscale status` (in PowerShell) |
| Port proxy correct | `netsh interface portproxy show all` (in PowerShell) |
| Claude Code installed | `claude --version` (in WSL) |

---

## Session Lifetime

| Situation | Session |
|---|---|
| Close terminal window on PC | ✅ Survives |
| Disconnect Termius on iPhone | ✅ Survives |
| PC screen locks / sleeps | ✅ Survives |
| Detach with Ctrl+b d | ✅ Survives |
| PC restarts or shuts down | ❌ Dies — follow reboot checklist |
| WSL manually shut down | ❌ Dies — run `start-claude` again |
| Type `exit` inside tmux | ❌ Dies — use `Ctrl+b d` instead |

---

## Risks to Be Aware Of

### WSL IP changes on every restart
The port proxy breaks after reboot. Re-run `update-wsl-proxy.ps1`, or automate it as a Windows startup task in Task Scheduler.

### SSH does not auto-start in WSL
After WSL restarts, run `sshstart` before trying to connect from iPhone. Optionally add `sudo service ssh start` to `~/.bashrc` to automate.

### Multiple sshd processes
Running `sudo /usr/sbin/sshd` manually while the service is also running causes conflicts. Always use `sudo service ssh start/stop/restart` only. Never run sshd directly.

### Missing /run/sshd directory
If SSH fails to start with "Missing privilege separation directory", run:
```bash
sudo mkdir -p /run/sshd
sudo service ssh start
```

### OneDrive sync conflicts
Editing the same note on iPhone and PC simultaneously without syncing first may create conflict copies. Always let Remotely Save sync before editing.

### Claude Pro vs API key
Claude Code uses your Pro subscription login — no separate API key needed. The Anthropic API (for plugins like CAO) is a separate product billed per token from console.anthropic.com.

---

## Troubleshooting

### "Socket is not connected" in Termius
Port proxy is pointing to wrong WSL IP.
```bash
# In WSL — get correct IP
hostname -I

# In PowerShell (Admin) — update proxy with correct IP
netsh interface portproxy delete v4tov4 listenport=2222 listenaddress=0.0.0.0
netsh interface portproxy add v4tov4 listenport=2222 listenaddress=0.0.0.0 connectport=2222 connectaddress=<WSL_IP>
```

### "Connection reset by peer"
SSH is not running in WSL.
```bash
sshstart
```

### SSH stuck on port 22 instead of 2222
Check for override config files and duplicate Port entries.
```bash
# Check for override files
sudo cat /etc/ssh/sshd_config.d/*.conf

# Check for duplicate Port lines
sudo grep -n "Port" /etc/ssh/sshd_config

# Fix: ensure only Port 2222 exists, then stop and start (not restart)
sudo service ssh stop
sudo service ssh start
sudo ss -tlnp | grep sshd
```

### "Missing privilege separation directory: /run/sshd"
```bash
sudo mkdir -p /run/sshd
sudo service ssh start
```

### tmux session not found after reboot
PC restarted — session is gone. Start fresh:
```bash
start-claude
claude
```

### Port proxy shows 127.0.1.1 instead of WSL IP
Use `hostname -I` (capital I) not `hostname -i` (lowercase i). Delete old proxy and re-add:
```bash
# In WSL
hostname -I
```
```powershell
# In PowerShell (Admin)
netsh interface portproxy delete v4tov4 listenport=2222 listenaddress=0.0.0.0
netsh interface portproxy add v4tov4 listenport=2222 listenaddress=0.0.0.0 connectport=2222 connectaddress=<CORRECT_IP>
```

---

## Convenience Tips

- Use `tc` from Termius — one word to attach to Claude session
- Use `start-claude` after every reboot — navigates to vault and starts tmux in one command
- Save your Termius host with a label like "Home PC" — one tap to connect
- Name tmux sessions consistently (`claude`) so muscle memory kicks in
- Automate `update-wsl-proxy.ps1` as a Windows startup task to skip the manual step after reboot
- In Obsidian mobile, use a dedicated `inbox/` folder for quick captures — ask Claude to process it in batch
- **Never type `exit` inside tmux** — always detach with `Ctrl+b d` to keep the session alive
