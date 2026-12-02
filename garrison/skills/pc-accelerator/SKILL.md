---
name: pc-accelerator
description: Windows PC work without screenshots. Picks the cheapest and fastest tool for finding files, driving desktop apps, reading or testing web pages and repeating manual work, with exact commands and limits. Use before taking a screenshot or opening a browser tab, and whenever the user says "you are too slow" on PC tasks.
---

# PC accelerator (Windows)

The aim is the same job in fewer steps, fewer images and less context.

## Order of tools (use the first one that fits)

1. **CLI, API, PowerShell or a connector.** If a connector (mail, drive, cloud) or a command line solves it, do not move the job to a browser or the screen.
2. **Finding files: `es` (Everything CLI).** Do not scan a disk with `Get-ChildItem -Recurse` or a wide glob. Glob and Grep are for the project folder only.
3. **Browser:**
   - Page that needs no sign-in, your own site, tests: `playwright-cli` with a separate browser profile. The page summary goes to a file; only its path enters the context.
   - A site that needs the user's own session: the Chrome extension, one tab only. Read and click with page JavaScript and group steps in one batch. `navigate` and tab-context calls return about 1,700 characters each, so do not call them needlessly.
4. **Desktop app: `uia.ps1`** (bundled, uses Windows' own UI Automation, nothing to install). It returns text instead of pictures. It deliberately refuses browsers and terminals.
5. **Repeated work:** the second time the same manual job appears, write a script (PowerShell or node) and schedule it with Task Scheduler. Do not call the model every time.
6. **Last resort: a screenshot.** Scale 0.5, zoom only the needed region, group actions in a batch and look once at the end.

## Commands

```
# Files (Everything; all disks, about 0.1-0.2 s)
es -n 20 "report.docx"
es -n 20 ext:pst
es -n 20 path:myproject NOTES.md
es -n 20 dm:today ext:pdf

# Desktop (uia.ps1; each call 0.2-1.5 s, a few lines of output)
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" pencereler -Ara outlook      # list windows: hwnd | process | title
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" oku   -Pencere <hwnd|title|process>   # visible text (dialog state, error text)
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" liste -Pencere <hwnd> -Tur Button,Edit
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" tikla -Pencere <hwnd> -Ad 'Add account'
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" yaz   -Pencere <hwnd> -Ad 'Email' -Metin 'name@example.com'
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" bekle -Pencere <hwnd> -Ad 'Success' -Sure 30   # instead of a fixed wait
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" kapat -Pencere <hwnd>        # close one window

# Browser without sign-in (playwright-cli)
playwright-cli open https://example.com
playwright-cli snapshot
```

The command names of `uia.ps1` are Turkish (`pencereler` = windows, `oku` = read, `liste` = list, `tikla` = click, `yaz` = type, `bekle` = wait, `kapat` = close). Put a small `uia.cmd` wrapper on your PATH if you want to type `uia` only.

Install the file search once: `winget install voidtools.Everything voidtools.Everything.Cli`.

## Rules

- **Screenshots** only for what UIA, JavaScript or text cannot read. Not after every step.
- **Waiting:** never a fixed sleep. Use `uia ... bekle`, or wait for a condition in the page with JavaScript.
- **Reading files:** find the place first (`es`, Grep), then read the part with offset and limit.
- **Same query twice:** never. Keep window handles and OAuth URLs once you have them.
- **Safety:** these tools never click or type in browsers or terminals, and that limit is never worked around with another tool. Never type a password. Keep Everything's HTTP or ETP server switched off.

## Known traps

- A minimized WebView2 window (new Outlook) does not expose its content. `uia` restores it but does not bring it to the front.
- Opening the new Outlook with an app launcher can create a new window each time (nine piled up once). Find the open one with `pencereler -Ara`, close the extras with `kapat`.
- Everything indexes for about 30 s after start. If `es` says "IPC not found", start `Everything.exe -startup`.

## Measured once

| Job | Before | After |
|---|---|---|
| Find a file by name | `Get-ChildItem -Recurse` over a user folder: 102 s | `es`, all disks: 0.2 s |
| Read a dialog's state | screenshot, about 400 to 1,600 image tokens | `uia oku`: 0.9 s, about 15 lines of text |
| Open and read a page | Chrome extension `navigate`: about 1,700 characters per call | `playwright-cli`: 3.2 s, 401 characters in context |
