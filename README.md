# informe-historico-con-fuentes

A Claude skill for researching and writing historical reports with verified sources. It works with one subagent per era, keeps a local source archive, and writes the report section by section into Claude Docs or Notion (or a local Markdown file when neither is connected). The instructions are in English; the report comes out in whatever language you ask in.

## Installation

```sh
git clone git@github.com:kddlb/informe-historico-con-fuentes.git ~/.claude/skills/informe-historico-con-fuentes
```

On Windows, the folder is `%USERPROFILE%\.claude\skills\informe-historico-con-fuentes`. Then install the dependencies per `INSTALL.md`: the claude.ai connectors (Firecrawl, YouTube, Exa, and Claude Docs or Notion), which the skill prefers, or their local alternatives, plus the command-line tools for Debian/Ubuntu, Fedora, Arch, Windows or macOS.

## Contents

- `SKILL.md`: the workflow, the tone choice, the evidence rules, the language rule and the requirements.
- `references/`: tools by kind of source, the subagent brief template, and notes for editing in Claude Docs and in Notion.
- `scripts/notion_to_md.py`: converts a fetched Notion page to plain Markdown (for the NotebookLM package).
- `INSTALL.md`: what to install on each system.

First used for the report on the RIDA network and Magic TV (September 2026).
