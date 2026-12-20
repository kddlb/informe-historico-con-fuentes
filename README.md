# informe-historico-con-fuentes

A Codex skill for researching and writing historical reports in the language you request. Full reports on any topic require at least 13,000 words of sourced prose, verified after editing. The skill verifies claims against primary sources, keeps a local evidence archive and fills a live draft section by section. Claude users can still use the same skill.

## Install for Codex

With Git installed, run this in a terminal or PowerShell.

```sh
git clone https://github.com/kddlb/informe-historico-con-fuentes.git "$HOME/.agents/skills/informe-historico-con-fuentes"
```

For an unpublished checkout, copy this directory to the same destination instead. See [Codex skill locations](https://learn.chatgpt.com/docs/build-skills) and [setup and Claude compatibility](INSTALL.md).

## Try it

> $informe-historico-con-fuentes Investiga la historia completa de Magic TV en Chile con fuentes verificadas. Usa un tono serio.

Codex starts in ChatGPT Pages, then tries Notion and finally local Markdown if needed. You can name a different destination. To continue an existing report, provide its link or path. If the assistant cannot read it, supply an export or paste the text.

Researchers cover different eras in parallel when available. A single agent can also work sequentially and disclose its own review. Research files stay under `research/` in the working directory. Use a separate working directory for each investigation. Ask for a NotebookLM package to export the report and sources.

**Paid audio transcription** is pre-authorized under this skill's instructions for YouTube and TikTok evidence when free material is insufficient. The agent reports the videos and approximate minutes afterward. Specify any spending limits before research starts.

See [the workflow](SKILL.md), [Pages guide](references/pages.md) and [research tools](references/sources-and-tools.md).

First used for the report on the RIDA network and Magic TV (September 2026).
