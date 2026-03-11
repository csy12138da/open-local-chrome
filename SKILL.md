---
name: open-local-chrome
description: Open Google Chrome in the local Linux desktop session from nanobot chats, then continue website interaction with Playwright MCP. Use when the user asks to open a site locally first and then browse, click, read, or automate the page, especially after direct google-chrome calls fail with "Missing X server or $DISPLAY".
---

# Open Local Chrome

Use this skill when the user wants nanobot to open Chrome on the same machine that is running nanobot, then continue interacting with the site by using Playwright tools.

This skill exists because direct `google-chrome` calls from chat often miss the desktop session environment and fail with `Missing X server or $DISPLAY`.

## When To Use

Use this skill when the request is any of:

- Open Chrome locally and visit a site
- Launch Chrome from Feishu or another chat channel, then continue browsing
- Open a URL locally, then inspect, click, fill, or navigate it with Playwright
- Retry after a previous `Missing X server or $DISPLAY` failure

Do not use this skill when the user only wants headless automation and does not care about opening a visible local Chrome window.

## Execution Rules

When this skill is used:

1. First open local Chrome by using the wrapper script. Do not call `google-chrome` directly.
2. Use the `exec` tool to run the script by absolute path:

```bash
bash /home/chenshiyu/.nanobot/workspace/skills/open-local-chrome/scripts/open_local_chrome.sh
```

3. If the user gave a URL, pass it as the first argument:

```bash
bash /home/chenshiyu/.nanobot/workspace/skills/open-local-chrome/scripts/open_local_chrome.sh "https://www.bilibili.com"
```

4. After the script succeeds, use Playwright MCP to operate on the same site. Typical sequence:

```text
mcp_playwright_browser_navigate(url=...)
then snapshot / click / type / press_key as needed
```

5. If the user asked only to open a site, stop after:
- opening local Chrome with the script
- optionally calling `mcp_playwright_browser_navigate` to load the same URL

6. If the user asked to continue browsing or operating the site, keep using Playwright tools for the rest of the task.
7. If the script fails, return the actual stderr or command output. Do not infer that the machine is headless unless the script output proves it.
8. If Playwright is unavailable or disconnected, say explicitly:
- local Chrome launch was attempted
- Playwright control is unavailable

## Workflow

1. Extract the target URL if one was given.
2. Run the wrapper script with that URL to open visible local Chrome.
3. Use Playwright MCP to navigate to the same URL.
4. Continue the requested website actions with Playwright.
5. Report real command or tool failures without replacing them with generic guesses.

## Notes

- The script injects desktop-session environment variables with machine-specific defaults.
- The visible Chrome window and the Playwright-controlled browser may not be the exact same browser process. Follow the required sequence anyway: open local Chrome first, then use Playwright for control.
- This skill assumes the Playwright MCP server is already configured in nanobot.
- The script is safe to retry.