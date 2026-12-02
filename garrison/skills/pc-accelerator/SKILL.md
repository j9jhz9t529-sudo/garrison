---
name: pc-accelerator
description: Windows PC work without screenshots. Picks the cheapest and fastest tool for finding files, driving desktop apps, reading or testing web pages and repeating manual work, with exact commands and limits. Works in the background by default so the user can keep using the PC (no mouse takeover, no focus stealing). Use before taking a screenshot or opening a browser tab, and whenever the user says "you are too slow" on PC tasks. Turkish triggers - PC kullanımı, hızlandır, çok yavaşsın, arka planda çalış.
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
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" bosta                        # seconds since the user last touched mouse or keyboard, plus the front window
powershell -File "${CLAUDE_SKILL_DIR}/uia.ps1" tikla -Pencere <hwnd> -Ad 'Send' -Onde   # mouse/focus only if really needed: waits for 5 s of user idle, then restores the cursor and the previous window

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

## Background mode (default): never block the user's PC

The user keeps working while you run jobs. A job must not take their mouse, keyboard or screen.

1. **Pick the route that needs no screen, focus or mouse:** CLI, API, PowerShell, connectors; `playwright-cli` (separate profile); `uia` (its Invoke, Toggle, Select and Value actions run without focus or mouse).
2. **Forbidden while the user may be working:** SendKeys, moving the mouse, bringing a window to the front, full-screen screenshots, desktop-control mouse takeover, overwriting the user's clipboard. `uia` does none of these by default: if a step needs the mouse or focus it does NOT do it and says why (exit code 9), and it does not restore a minimized window (it only leaves a note).
3. **Browser:** open the tab in the background, do not bring it to the front, use one tab, never touch the tab the user has open.
4. **When the foreground is truly needed (`-Onde`):** check `uia bosta` first. The helper waits until the user has been idle for 5 s (at most 30 s, then it gives up with exit code 10), and afterwards puts the cursor and the previous front window back. If the user stays active, do other work and retry later; never force it.
5. **Long or heavy jobs:** hidden window and low priority: `Start-Process -WindowStyle Hidden`, process priority `BelowNormal` (`Idle` if very heavy); for scheduled jobs use Task Scheduler with `-Hidden` and `-RunOnlyIfIdle`. Avoid commands that open windows (`start`, `Invoke-Item`, converting a document by opening it in Word). `uia.ps1` already runs itself at `BelowNormal`.
6. **While waiting for the user** (a sign-in, an approval) do not put a window in front of them; prepare the next step.
7. **Clean up:** close the windows you opened (`uia ... kapat`) and leave no stray windows.
8. **Limit:** a minimized WebView2 window (new Outlook) cannot be read in the background. Use the mail connector or an API, or `-Onde` while the user is idle.

## Known traps

- A minimized WebView2 window (new Outlook) does not expose its content. `uia` restores it but does not bring it to the front.
- Opening the new Outlook with an app launcher can create a new window each time (nine piled up once). Find the open one with `pencereler -Ara`, close the extras with `kapat`.
- Everything indexes for about 30 s after start. If `es` says "IPC not found", start `Everything.exe -startup`.

## Windows and PowerShell traps

- **Encoding (PowerShell 5.1):** `Get-Content` or `Set-Content -Encoding utf8` reads a UTF-8 file as ANSI, corrupts non-English letters and adds a BOM. Edit text and JSON with the editor tool, node, or `python -I`, not with PowerShell file writes.
- **Python and Windows paths:** `\v`, `\t` and similar escapes in a path string silently corrupt it. Build the path with `/` or `chr(92)`.
- **Non-ASCII patterns in remote scripts:** a regex with letters such as İ, Ğ or Ş sent with `Invoke-Command -FilePath` breaks on the far side and silently matches nothing. Use `-ScriptBlock` (inline) for those, and `-FilePath` only for ASCII scripts.
- **Reading PDFs:** the file reader cannot draw PDF pages. Convert pages to PNG with `python -I` and pymupdf, then look at them.
- **Disk size:** Bash `du` can under-report the system drive. Measure with PowerShell and a small C# directory walk. When the drive fills, look first at security-software logs, the hibernation file and leftover browser profiles in the temp folder.
- **Controlled Folder Access (ransomware protection):** it blocks scripts from moving or deleting files in Documents and Desktop. Inside one admin script, allow the app temporarily and remove the permission in a `finally` block.
- **Heavy disk work** (hundreds of GB of zips, DISM): run it at low priority, and say the free disk space first.
- **Cloud virtual drives:** never load a browser extension or an automation file from a cloud virtual drive. At start-up the browser opens before the drive, and the extension silently fails to load. Load from a local folder and keep the drive only as the source.
- **Installing a program:** before installing, say in one line which account it will sign in with and what it will start syncing. A default install can start backing up whole user folders.
- **Browsers:** never close or restart the user's browser; work in one tab. Use a tool that can click (the browser extension), not a read-only desktop-control tool, and do not hand the user click paths. On a shared browser profile, changing the signed-in account on a site breaks the other sessions' work on that site: warn them first, and switch back when done.

## Measured once

| Job | Before | After |
|---|---|---|
| Find a file by name | `Get-ChildItem -Recurse` over a user folder: 102 s | `es`, all disks: 0.2 s |
| Read a dialog's state | screenshot, about 400 to 1,600 image tokens | `uia oku`: 0.9 s, about 15 lines of text |
| Open and read a page | Chrome extension `navigate`: about 1,700 characters per call | `playwright-cli`: 3.2 s, 401 characters in context |
