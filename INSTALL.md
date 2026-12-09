# What to install

The skill needs three research connections (Firecrawl, YouTube and Exa), one place to write the doc (Claude Docs or Notion; with neither, it writes a local Markdown file) and a few command-line tools. The YouTube connection (ytmcp) also handles TikTok. Searches are spread across Firecrawl, Exa and Claude's built-in WebSearch; the last one needs nothing installed. None of this installs itself: follow the section for your system.

## 1. Connections (same on every system)

### Recommended: claude.ai account connectors

In claude.ai → Settings → Connectors, enable:

| Connector | What for |
| --- | --- |
| Firecrawl | One of the three search engines, and the main tool for reading pages and PDFs. |
| YouTube | Transcripts, comments and contact sheets for YouTube and TikTok videos. This is the ytmcp server, which isn't in the connector directory: add it as a custom connector with `https://ytmcp.losnoco.net/mcp`. |
| Exa | One of the three search engines (the semantic one), and a fallback for reading pages. |
| Claude Docs | The doc the report is written in, by default. |
| Notion | The alternative home for the doc: used when you ask for the report in Notion, resume one from a Notion link, or Claude Docs isn't connected. Needs edit access to the page or teamspace you name; without a destination, the skill creates a private draft page. |

Connectors run in the cloud and follow your account: Claude Code, claude.ai and the desktop app all use them, without depending on your machine being on or on authenticating each install. The skill prefers them whenever they exist.

### Local alternative (Claude Code only)

If you can't use connectors, install the servers on your machine. In a terminal:

```sh
claude mcp add --scope user --transport http firecrawl https://mcp.firecrawl.dev/v2/mcp-oauth
claude mcp add --scope user --transport http ytmcp https://ytmcp.losnoco.net/mcp
claude plugin install exa@claude-plugins-official
claude mcp add --scope user --transport http notion https://mcp.notion.com/mcp   # optional, only if you write reports in Notion
```

Then open Claude Code, run `/mcp` and authenticate **firecrawl**, **ytmcp** and, if you added it, **notion**: the browser opens for OAuth. No keys to copy. Claude Docs has no local version: it's always an account connector.

If you have both variants of a service, that's fine: the skill picks the connector and keeps the local one as a fallback.

## 2. Command-line tools

| Tool | What for | Required |
| --- | --- | --- |
| `pdftotext`, `pdftoppm`, `pdfimages` (poppler) | Text and images from PDFs | Yes |
| `tesseract` with the Spanish language pack (`spa`), plus any other language your sources use | OCR for scanned PDFs; without the right pack it mangles accents and ñ | Yes |
| `yt-dlp` | YouTube subtitles, and TikTok metadata and video files, when the YouTube server drops | Yes |
| `jq` | Reading JSON from APIs | Yes |
| `gh` | GitHub | Only to update the skill |
| `tsanalyze` (TSDuck) | Analyzing digital TV captures (MPEG-TS) | No |

### Debian and Ubuntu

```sh
sudo apt install poppler-utils tesseract-ocr tesseract-ocr-spa yt-dlp jq gh
```

- `yt-dlp` from the repos is usually outdated, and YouTube breaks old versions. If it fails, install it with `pipx install yt-dlp`.
- `gh` is in Debian 12+ and Ubuntu 23.04+. On older versions use GitHub's repository: https://github.com/cli/cli/blob/trunk/docs/install_linux.md
- TSDuck isn't in the repos; there are `.deb` packages at https://github.com/tsduck/tsduck/releases

### Fedora

```sh
sudo dnf install poppler-utils tesseract tesseract-langpack-spa yt-dlp jq gh
```

TSDuck isn't in the repos; there are `.rpm` packages at https://github.com/tsduck/tsduck/releases

### Arch

```sh
sudo pacman -S poppler tesseract tesseract-data-spa yt-dlp jq github-cli
```

TSDuck is in the AUR: `tsduck`.

### Windows (winget)

```powershell
winget install oschwartz10612.Poppler UB-Mannheim.TesseractOCR yt-dlp.yt-dlp jqlang.jq GitHub.cli
winget install TSDuck.TSDuck   # optional
```

- The Tesseract installer ships English. For Spanish, download `spa.traineddata` from https://github.com/tesseract-ocr/tessdata and copy it into the install's `tessdata` folder, or pick "Spanish" in the graphical installer.
- Make sure `pdftotext` and `tesseract` end up on `PATH`: open a new terminal and run `pdftotext -v` and `tesseract --list-langs`.
- Claude Code on Windows runs the skill's commands with Git Bash.

### macOS (Homebrew)

```sh
brew install poppler tesseract tesseract-lang yt-dlp jq gh
brew install tsduck   # optional
```

## 3. Check

```sh
pdftotext -v && tesseract --list-langs | grep -x spa && yt-dlp --version && jq --version
claude mcp list | grep -iE 'firecrawl|ytmcp|youtube|exa|claude docs|notion'
```

Account connectors are checked under claude.ai → Settings → Connectors.
