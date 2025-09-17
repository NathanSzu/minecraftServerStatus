# Minecraft Server Status Webhook Notifier

This project checks the status of a Minecraft server and sends updates to one or more Discord webhooks. It is implemented using Windows batch scripts and requires Python for server status checks.

## Features
- Periodically checks Minecraft server status (online/offline, player count, ping)
- Sends updates to Discord webhooks when status or player count changes
- Configurable server IP and webhook URLs via text files
- Logs errors and execution history

## Requirements
- Windows (Batch script environment)
- Python 3.x (for `mcstatus`)
- `curl` (should be available by default on Windows 10+ or install manually)

## Setup

1. **Clone or Download the Repository**

```bash
git clone https://github.com/NathanSzu/minecraftServerStatus.git
cd minecraftServerStatus
```

2. **Install Python and mcstatus**

- Download and install Python 3 from [python.org](https://www.python.org/downloads/)
- Open a terminal and run:

```bash
pip install mcstatus
```

3. **Configure Your Server IP**

- Copy `server_ip.txt.example` to `server_ip.txt`:

```bash
cp server_ip.txt.example server_ip.txt
```
- Edit `server_ip.txt` and put your Minecraft server IP or hostname on the first non-empty, non-# line.

4. **Configure Your Webhook URLs**

- Copy `webhook_urls.txt.example` to `webhook_urls.txt`:

```bash
cp webhook_urls.txt.example webhook_urls.txt
```
- Edit `webhook_urls.txt` and add one Discord webhook URL per line (ignore lines starting with `#`).

5. **Run the Script**

Double-click `checkServerStatus.bat` in Explorer, or run from a terminal:

```bash
./checkServerStatus.bat
```

The script will check the server status every 15 minutes and send updates to your Discord webhooks.

## Files
- `checkServerStatus.bat` — Main script
- `send_webhook.bat` — Sends a payload to a single webhook
- `server_ip.txt` — Your server IP/hostname (edit this)
- `webhook_urls.txt` — Your Discord webhook URLs (edit this)
- `error_log.txt` — Error log
- `execution_counter.txt`, `last_players.txt`, `curl_response.txt` — Internal state files

## Troubleshooting
- Make sure Python and `mcstatus` are installed and available in your PATH.
- Make sure `curl` is available in your PATH.
- Check `error_log.txt` for any issues.

## License
MIT
