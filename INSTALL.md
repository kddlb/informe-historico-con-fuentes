# Installation

## 1. Codex

Install the skill using the [README](README.md). For a single repository, use `.agents/skills/informe-historico-con-fuentes` inside that repository instead of your home directory. Open a fresh Codex session and check that `$informe-historico-con-fuentes` appears in the skill picker.

Use a writable working directory for the report and source files. Enable web access and connect the services available to you through Codex apps or configured MCP servers. No Claude account is required.

| Capability | Use |
| --- | --- |
| Native web search and page reading | Find and open sources. Add another engine for independent searches. |
| Firecrawl and Exa | Search different indexes, read pages and retrieve PDFs. Missing engines reduce coverage. |
| YouTube and TikTok tools | Check captions, comments, contact sheets and paid transcription separately. The skill pre-authorizes paid transcription for necessary evidence. Specify any limits before starting. |
| ChatGPT Pages | Preferred live draft. Check create, read and edit access. |
| Notion | Second choice for a live draft. Grant access to any page you name. Python 3 runs the Markdown converter for snapshot and export. |
| Local Markdown | With neither document service connected, the report goes to `report/<slug>.md`. |

Subagents are optional. Without them the skill runs each era in turn and checks the finished draft in a separate pass.

### Optional Claude setup

For Claude Code, clone the same repository under `$HOME/.claude/skills/informe-historico-con-fuentes`. Claude prefers Claude Docs, then Notion, then local Markdown. For account connectors, enable the following in Claude settings.

| Connector | What for |
| --- | --- |
| Firecrawl | One of the three search engines, and the main tool for reading pages and PDFs. |
| YouTube | Transcripts, comments and contact sheets for YouTube and TikTok videos. This is the ytmcp server, which isn't in the connector directory: add it as a custom connector with `https://ytmcp.losnoco.net/mcp`. |
| Exa | One of the three search engines (the semantic one), and a fallback for reading pages. |
| Claude Docs | The doc the report is written in, by default. |
| Notion | The alternative home for the doc: used when you ask for the report in Notion, resume one from a Notion link, or Claude Docs isn't connected. Needs edit access to the page or teamspace you name; without a destination, the skill creates a private draft page. |

### Local alternatives for Claude Code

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

Install the utilities for the source types you expect. The checks below assume a POSIX shell unless marked PowerShell.

| Tool | What for | Needed for |
| --- | --- | --- |
| `pdftotext`, `pdftoppm`, `pdfimages` (poppler) | Text and images from PDFs | PDF extraction |
| `tesseract` with the Spanish language pack (`spa`), plus any other language your sources use | OCR for scanned PDFs; without the right pack it mangles accents and ñ | Scans |
| `yt-dlp` | YouTube subtitles, and TikTok metadata and video files, when the YouTube server drops | Video fallback |
| `jq` | Reading JSON from APIs | JSON APIs |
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
```

In PowerShell, use `Get-Command pdftotext, pdftoppm, pdfimages, tesseract, yt-dlp, jq` and `tesseract --list-langs`.

In the target session, try this read-only check.

> Check the available tools for informe-historico-con-fuentes. List the search engines, video tools, writable report destinations and agent support you can discover. Do not create a report, run searches or transcribe audio.

Tool discovery alone cannot confirm write permission. A new report should create one draft and immediately return its link or file path.
