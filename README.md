<div align="center">

```
╦   ╦ ╦ ╔══╗ ╦   ╦ ╔╗╔
║ ║ ║ ║ ║══╝ ║ ║ ║ ║║║
╚═╩═╝ ╩ ╩    ╚═╩═╝ ╝╚╝
```

 WPS Security Auditing Tool for Android / Termux

[![Version](https://img.shields.io/badge/version-1.0.0-brightgreen)]
[![Platform](https://img.shields.io/badge/platform-Android%20%2F%20Termux-blue)](https://termux.dev)
</div>

---

## Overview

WIPWN is a WPS (Wi-Fi Protected Setup) security auditing tool built for Android devices running Termux. It automates Pixie Dust and Bruteforce attacks against WPS-enabled routers, allowing security researchers and network administrators to evaluate the strength of their own wireless infrastructure.


> This tool is intended for authorized security testing only. Only use it on networks you own or have explicit permission to test.

---

## Requirements

- Android device with root access (Magisk or KernelSU)
- [Termux](https://f-droid.org/en/packages/com.termux/) installed (from fdroid. not from playstore)
- Root-capable WiFi adapter (internal wlan0 or external)

---

## Installation

WIPWN installs globally. Once set up, you can run it from any directory using the `wipwn` command.

### Method 1 — One Command (Recommended)

```bash
curl -sLo installer.sh https://raw.githubusercontent.com/ALAMIN2K7/WIPWN/main/installer.sh && bash installer.sh
```

This will automatically update packages, install all dependencies, clone the repository, and register the `wipwn` global command.

### Method 2 — Manual

```bash
pkg update && pkg upgrade -y
pkg install root-repo git tsu python wpa-supplicant pixiewps iw -y
git clone https://github.com/ALAMIN2K7/WIPWN.git
cd WIPWN 
chmod +x installer.sh
bash installer.sh
```

---

## Commands

| Command | Description |
|---|---|
| `wipwn` | Run WIPWN with default settings (wlan0 + Pixie Dust) |
| `wipwn fix` | Fix root / superuser issues |

---

## Usage

**Default run — scan nearby networks and attack:**
```bash
wipwn
```

**Pixie Dust on a specific router:**
```bash
wipwn -i wlan0 -b <BSSID> -K
```

**Bruteforce on a specific router:**
```bash
wipwn -i wlan0 -b <BSSID> -B
```

**Pixie Dust without touching Android WiFi settings:**
```bash
wipwn -i wlan0 -K --dts
```

**Resume a previous session:**
```bash
wipwn --list-sessions
wipwn -i wlan0 --resume-session <BSSID>
```

**Generate an HTML report:**
```bash
wipwn -i wlan0 -b <BSSID> -K --html-report
```


---

## Troubleshooting

**"No superuser binary detected"**

Run the built-in fix first:
```bash
wipwn fix
```

If the issue persists, use the dedicated fix script:
```bash
curl -sO https://raw.githubusercontent.com/ALAMIN2K7/WIPWN/main/fix.sh && chmod +x fix.sh && ./fix.sh
```
---

**Common issues and fixes**

| Problem | Fix |
|---|---|
| "Run it as root" error | Run `su` first, then retry |
| "Unable to up interface" | Check interface name with `ip link show` |
| wpa_supplicant crash | Run `pkill wpa_supplicant`, then retry |
| No WPS networks found | Disable Location/GPS, toggle WiFi off and on |
| Router keeps locking | Add `-d 3` delay or use `--lock-delay 120` |
| WiFi rfkill blocked | Use `--handle-rfkill` or run `rfkill unblock wifi` |
| Pixie Dust not working | Router may not be vulnerable — switch to Bruteforce (`-B`) |

---

## Disclaimer

WIPWN is provided for educational and authorized penetration testing purposes only. You are solely responsible for ensuring you have permission to test any network. The author is not liable for any misuse, damage, or legal consequences resulting from the use of this tool.

---

## Special Thanks

Honorable mentions include: rofl0r, Rayhan, Alamin, Sojib, Sanji, Mustakin, Sakib, rizzi, Sakibur

---