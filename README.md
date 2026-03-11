# Open Local Chrome

Open Google Chrome in the local Linux desktop session from AI agent chats, then continue website interaction with Playwright MCP.

## Why This Skill?

When running AI agents (like nanobot) on a Linux machine with a desktop environment, direct `google-chrome` calls from chat often fail with:

```
Missing X server or $DISPLAY
The platform failed to initialize
```

This skill provides a wrapper script that injects the necessary desktop session environment variables, allowing Chrome to launch successfully in the visible desktop.

## Features

- ✅ Auto-detects and injects `DISPLAY`, `XAUTHORITY`, `XDG_RUNTIME_DIR`, `DBUS_SESSION_BUS_ADDRESS`
- ✅ Supports multiple Chrome binary locations
- ✅ Pass any URL as argument
- ✅ Works with Playwright MCP for continued automation
- ✅ Safe to retry on failure

## Installation

```bash
# Clone the repository
git clone https://github.com/csy12138da/open-local-chrome.git
cd open-local-chrome

# Make the script executable
chmod +x scripts/open_local_chrome.sh
```

## Usage

### Basic Usage

```bash
# Open Chrome with default page
bash scripts/open_local_chrome.sh

# Open Chrome with specific URL
bash scripts/open_local_chrome.sh "https://www.bilibili.com"
```

### With AI Agents (nanobot)

This skill is designed to work with AI agents that have Playwright MCP configured:

1. Agent calls the script to open visible Chrome
2. Agent uses Playwright MCP to navigate and interact with the same URL
3. User can see the browser while agent automates it

Example workflow:
```bash
# Step 1: Open local Chrome
bash scripts/open_local_chrome.sh "https://example.com"

# Step 2: Use Playwright MCP for automation
# (via mcp_playwright_browser_navigate, click, type, etc.)
```

## Requirements

- Linux with desktop environment (X11)
- Google Chrome or Chrome-based browser installed
- Playwright MCP (optional, for continued automation)

## How It Works

The script:

1. Detects the current user's UID
2. Sets default environment variables:
   - `DISPLAY=:1` (common for local sessions)
   - `XDG_RUNTIME_DIR=/run/user/$UID`
   - `DBUS_SESSION_BUS_ADDRESS=unix:path=$XDG_RUNTIME_DIR/bus`
3. Searches for `XAUTHORITY` file in common locations
4. Finds Chrome binary in common paths
5. Launches Chrome with `--new-window`
6. Checks for X server errors and reports them

## Troubleshooting

### "google-chrome not found"

Install Google Chrome:
```bash
# Ubuntu/Debian
wget -q -O - https://dl.google.com/linux/linux_signing_key.pub | sudo apt-key add -
echo "deb [arch=amd64] http://dl.google.com/linux/chrome/deb/ stable main" | sudo tee /etc/apt/sources.list.d/google-chrome.list
sudo apt update && sudo apt install google-chrome-stable
```

### "Missing X server"

The machine may not have a running X server. Check:
```bash
echo $DISPLAY
ps aux | grep X
```

### Chrome opens but Playwright can't connect

Playwright MCP and local Chrome are separate browser instances. Use Playwright's `browser_navigate` to load the same URL after opening local Chrome.

## License

MIT License

## Author

Simon Chan

## Related

- [Playwright MCP](https://github.com/microsoft/playwright) - Browser automation
- [nanobot](https://github.com/nanobot-ai/nanobot) - AI agent framework