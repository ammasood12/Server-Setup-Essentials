# Server Setup Essentials (SSE)

SSE is an interactive Bash toolkit for setting up and maintaining Linux servers.

## Install or launch

Run this command in a **root Bash shell** with curl installed. It opens the menu if SSE is already installed. On a new server, it installs SSE first and opens the menu after a successful installation.

```bash
if command -v sse &> /dev/null; then sse; else (set -o pipefail && curl -fsSL https://raw.githubusercontent.com/ammasood12/Server-Setup-Essentials/main/install.sh | bash) && sse; fi
```

The installer downloads the launcher and its ten required modules from the root of the main branch into `/opt/sse`. It creates the `sse` command at `/usr/local/bin/sse`.

## Update SSE

Run `sse update` as root to download the latest scripts. Check the installed version with `sse version`. From the menu, choose **11 – Update Script & Restart** to update and reopen SSE.

If an older installation still looks for `main/sse/`, run the root installer directly to refresh it.

```bash
(set -o pipefail && curl -fsSL https://raw.githubusercontent.com/ammasood12/Server-Setup-Essentials/main/install.sh | bash)
```

## Main menu

| Option | Task |
| --- | --- |
| 1–2 | Run full or partial quick setup |
| 3 | Select software packages to install |
| 4–5 | Set the time zone or change the hostname |
| 6 | Configure swap |
| 7–8 | Manage networking or optimize logs |
| 9 | Run benchmarks and media tools |
| 10 | Update and upgrade system packages |
| 11 | Update SSE and restart the menu |
| 12 | Check certificates |
| 0 | Exit and display the log file path |
