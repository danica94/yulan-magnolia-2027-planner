# Magnolia Planner · 玉兰手帐

**English** · [中文](README.zh-CN.md)

A digital planner for December 2026 to December 2027, made to look and feel like a paper notebook: you turn its pages, and every page has its own magnolia. It comes as a web page and as a Mac desktop app, each in English (Magnolia Planner) and Chinese (玉兰手帐).

### ⬇︎ Download (Mac)

- **[Download the English version (Magnolia Planner)](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest/download/Magnolia-Planner-English.zip)**
- [Download the Chinese version (玉兰手帐)](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest/download/Yulan-Planner-Chinese.zip)

The download starts straight away (about 43 MB). Every version is on the [Releases page](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest).

Want to change the font or the code? You don't need the app above; see [Changing the code yourself](#changing-the-code-yourself).

> [!IMPORTANT]
> **macOS blocks the first launch. This is expected and the app is safe.** You will see "'Magnolia Planner' Not Opened", because the author has not paid for Apple's notarization. Do this once and it opens normally from then on:
>
> 1. In that window, click **Done** (**not** Move to Trash).
> 2. Open **System Settings → Privacy & Security** and scroll down to the Security section.
> 3. Next to "'Magnolia Planner' was blocked to protect your Mac", click **Open Anyway** and enter your Mac's password.
> 4. Open the app again and click **Open Anyway** in the window that appears.
>
> The Open Anyway button only appears for about an hour after you try to open the app. If you can't find it, double-click the app again and go straight to System Settings.

![Cover](docs/en/cover.jpg)
![A day](docs/en/day.jpg)
![A week](docs/en/week.jpg)
![A month](docs/en/month.jpg)

Everything written in the screenshots is sample content.

## How to use

1. **Open:** click the cover and the planner opens at today. Below the cover you can switch between the red wall and the yellow wall.
2. **Write:** click any box and start typing. Everything saves as you go.
3. **Turn pages:** drag the paper left or right from any blank spot, or click the page numbers on either side. A swipe on a trackpad turns exactly one page.
4. **Tabs on the right:** 🔍 is search, Today brings you back to today, and the twelve months below take you to that month.
5. **Mood magnolia:** click the magnolia beside the date to go from bud to half open to full bloom; click again to take it off. Each day's bloom also shows on the week and month pages.
6. **To-dos:** click the circle to tick an item off with a vermilion stroke; the item is then struck through. If something was left unfinished last time, today's page asks whether to carry it over; it only moves when you click, and you can undo it.
7. **Week page:** one box per day, one plan per line. Each line also appears in that day's Other to do, and editing either one changes both.
8. **Month page:** the right-hand page lists what you wrote on each day of the month, week by week; click a day to turn to it. Type in the search box to see results from the whole year.
9. **Silk ribbon bookmark:** it rests on the last page you wrote on; click the end showing above the book to turn there.

**Only in the Mac app**
- A small closed book sits on your desktop; click it to open the planner. Drag it to move it; right-click it to change the cover or the size.
- Saves as you write, and keeps a daily backup on the Mac, every day kept; right-click to restore any day.
- Can also back up to your iCloud Drive (off by default; tick Back up to iCloud automatically in the right-click menu), in a folder named "Magnolia Planner Backups": one copy per day for 30 days and one per month kept for good, so your writing survives even if the Mac is lost or broken.
- One-click export (right-click the book, or press ⌘E while it is open): a Word document ordered by date, a spreadsheet, and the raw JSON record.
- Can open automatically when you log in.

## Design highlights

- **It behaves like a real notebook:** the paper has the fibres of xuan paper, and a page turn bends the whole sheet over instead of sliding sideways.
- **A year of magnolias:** a different magnolia for every day, week and month, 466 in all, following the seasons from winter buds and spring blossom to falling petals, summer leaves and bare autumn branches with next year's buds.
- **Mood kept as a flower:** no scores and no emoji. One click opens the magnolia from bud to full bloom, and the week and month pages show how the days have been flowering.
- **No empty pages for days you skipped:** past days with nothing written are passed over when you turn pages, so the notebook never fills with blank sheets. To write about one later, open it from the month page.
- **A bookmark that moves itself:** a vermilion satin ribbon sits on the last page you wrote on. When you write the first word on a new page it drops in from the top of the book, onto the side you are not writing on, so it never covers your words.
- **Stays tidy when you write a lot:** a long to-do shrinks into two lines of smaller text; New ideas and Feedback lend each other spare lines; when a box is truly full, three dots in its corner show there is more.
- **Plans and to-dos are one thing:** what you plan on the week page is that day's to-do list, so nothing has to be copied twice.
- **Asks before carrying tasks over:** unfinished items are never pushed into today on their own; they move only when you click, and the move can be undone.
- **Your writing stays on your Mac:** no account, and nothing is uploaded anywhere. It backs up every day, can back up to your own iCloud, and exports in one click.

## Download and install

1. Download the version you want: [English](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest/download/Magnolia-Planner-English.zip) or [Chinese](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest/download/Yulan-Planner-Chinese.zip). They are also on the [Releases page](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest).
2. Unzip it, **drag the app into Applications**, and open it from there. It also works if you open it straight from Downloads, but Open at login won't take effect.
3. macOS blocks the first launch: follow the four steps under "Download" above once (Done → System Settings → Privacy & Security → Open Anyway). After that it opens normally.
4. A small closed book appears on your desktop. Click it to open the planner at today.

**Dates:** the planner runs from December 2026 to December 2027; there are no pages after that.

**Requires** macOS 14 or later, on Apple silicon or Intel. Windows, iPhone and iPad are not supported.

**The first time it opens**, the app sets itself to open at login, and macOS may show a "Login item added" notice. This is the default. If you don't want it, right-click the book on your desktop and untick Open at login; tick it again any time to turn it back on.

**Updating:** from 1.1 on, the app tells you when a new version is out (it checks at most once a day); click Download. Replace the old app in Applications with the new one. Your writing is stored separately and is kept. Version 1.0 has no prompt, so if you have 1.0, download the new version from the links above and replace it.

**Uninstalling:** right-click the book, choose Quit and remove from desktop, then drag the app from Applications to the Bin. Your writing is not deleted automatically; to remove it too, delete the folder listed under "Where your writing is kept".

**The English and Chinese versions** are separate apps. You can install both; each keeps its own writing, and they cannot see each other's.

## Changing the code yourself

First, which one do you want?

| You want to | Download | Where |
|---|---|---|
| Just use the planner | The finished app (`.zip`) | The Download links at the top of this page, or the [Releases page](https://github.com/danica94/yulan-magnolia-2027-planner/releases/latest) |
| Change the font, the look or how it works | The source code | The green **Code** button on the repository page → **Download ZIP** |

The app on the Releases page is finished and can't be edited. To change something, download the source code, make your change, then double-click one file: it builds the new app and replaces the old one. Three steps:

### 1. Download the source code

Open the [repository page](https://github.com/danica94/yulan-magnolia-2027-planner), click the green **Code** button above the file list, choose **Download ZIP**, and unzip it. You don't need a GitHub account.

### 2. Make your changes

| To change | How |
|---|---|
| The handwriting font | Drop a font file you have the right to use (`.ttf` or `.otf`) into the `fonts` folder, no renaming needed. Only one, besides the LXGW WenKai already there |
| The pages: look, wording, layout and features | Edit `web/book.html` |
| The English wording | Edit `i18n/en.py` |
| The covers and illustrations | Replace the pictures in `art/` |
| The book on the desktop, saving, backups and export | Edit `mac/main.swift` |

What every file does is listed under [Files](#files).

### 3. Double-click "Build and install"

Double-click **生成并安装 Build and install.command** in the folder, type 1 (Chinese) or 2 (English) in the window that opens, and press Return. It builds the new app, replaces the one in Applications and opens it. Your writing is kept, and an app you build yourself opens without the macOS warning.

The first time only, there are two extra steps:
- **macOS blocks the file**, just as it blocks the app the first time. Click Done, then go to System Settings → Privacy & Security and click Open Anyway.
- **You are asked to install Apple's developer tools.** Click Install, wait a few minutes for it to finish, then double-click the file again.

<details>
<summary>If you use Terminal, you can run the commands yourself</summary>

| Command | Builds |
|---|---|
| `python3 build.py --mac --en` | English Mac app, `build/Magnolia Planner.app` |
| `python3 build.py --mac` | Chinese Mac app, `build/玉兰手帐.app` |
| `python3 build.py --en` | English web version, `build/Magnolia Planner.html` |
| `python3 build.py` | Chinese web version, `build/玉兰手帐.html` |

Open a web version in Chrome or Safari to check your changes; it does not save anything. You can also get the source with `git clone https://github.com/danica94/yulan-magnolia-2027-planner.git`.

</details>

### Good to know

- **When a new official version comes out, your own build will also say a new version is available.** If you click Download and replace your app with it, your changes (a different font, say) are gone. To get the new version and keep your changes, download the new source code, make your changes again and rebuild. To stop the prompt, search `mac/main.swift` for `self.checkUpdate()`, delete the two lines it appears on, and rebuild.
- You may use your changed version yourself and share it for non-commercial use, but not use it commercially; see [License](#license).

## Fonts

Handwritten text uses [LXGW WenKai](https://github.com/lxgw/LxgwWenKai), included in `fonts/`. The build puts it inside the web version and the app, so the planner looks the same on every Mac. In the English version, Latin letters use Iowan Old Style, which comes with every Mac; Chinese characters still use LXGW WenKai. LXGW WenKai is licensed under the [SIL Open Font License 1.1](fonts/OFL.txt), which allows free use and redistribution; its licence is separate from this project's.

To use a different font, drop a `.ttf` or `.otf` file you are licensed to use into the `fonts` folder and build again (see above); it then replaces LXGW WenKai. See [fonts/README.md](fonts/README.md).

## Where your writing is kept

- Only on your own Mac. Neither the author nor anyone else can see it:
  - English version: `~/Library/Application Support/Magnolia Planner/`
  - Chinese version: `~/Library/Application Support/玉兰手帐/`
- That folder holds the record file and a backup for every day. Right-click the book and choose Open the records folder to go there.
- If you turn on Back up to iCloud automatically in the right-click menu, a copy also goes to your own iCloud Drive ("Magnolia Planner Backups" for the English version, "玉兰手帐备份" for the Chinese one). It is off by default, so backups stay on your Mac unless you turn it on.
- The app goes online for one thing only: at most once a day it asks GitHub whether there is a newer version. It asks for the version number only and never sends anything you wrote; if there is a new version it shows a prompt, and only clicking Download opens the download page. It works fine offline. The web version keeps nothing.

## Files

| Path | What it holds |
|---|---|
| `web/book.html` | Every page, style and interaction of the notebook; this is the web version |
| `web/flip.js` | The page-turn animation (WebGL) |
| `mac/main.swift` | The Mac app: the book on the desktop, the window, saving, backups and export |
| `mac/adapt.py` | Turns the web version into the app's page: connects saving and removes the sample content |
| `mac/icon.html` | The source of the app icon, rendered in a browser and saved as `AppIcon.icns` |
| `mac/test.swift` | A hidden test mode, compiled in only with `-D TEST` |
| `art/` | The covers, the mood magnolias and the 466 illustrations |
| `fonts/` | The LXGW WenKai handwriting font and its licence |
| `tests/` | Page check scripts |
| `i18n/en.py` | English version: the English for every Chinese line in the page |
| `build.py` | Builds the web version and the Mac app |
| `生成并安装 Build and install.command` | Double-click to build the Mac app and replace the one you installed |

The covers and illustrations were drawn locally by a custom renderer. That renderer is not part of this repository, so the finished images are included instead.

## Tests

`tests/page-test.js` runs appended to the end of the built web page (in headless Chrome) and prints PASS or FAIL for each check. A few checks are written around the December 2026 sample dates and may fail on other dates.

## License

This is a **source-available, noncommercial** project, not open source in the usual sense.

- **You may** download it, use it yourself, change and adjust it, and share it with others for noncommercial use. Study, research, hobby use, schools and charities are all fine.
- **You may not** use it commercially, for example by selling the app or a changed version, or by putting it in a paid product or service.
- **Code** (`.html` `.js` `.swift` `.py` `.sh`): [PolyForm Noncommercial 1.0.0](LICENSE).
- **Images** (the covers, illustrations and screenshots in `art/` and `docs/`, and the icon and desktop covers in `mac/`): [CC BY-NC 4.0](ART-LICENSE.md). You may use and adapt them with credit, but not commercially.

For commercial use, please ask the author first through Issues.
