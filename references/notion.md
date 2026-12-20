# Working the report in Notion

Read this before the first edit when the report lives in Notion (see "Where the report lives" in `SKILL.md`). Page content is Notion-flavored Markdown: before writing the first time, read its spec with `notion-fetch` on `notion://docs/notion-flavored-markdown-spec` (or the server's resource of the same URI). This file summarizes what was tested against the real connector and what avoids broken edits.

The tools: `notion-create-pages`, `notion-update-page`, `notion-fetch`, `notion-create-comment`, `notion-search`, `notion-page-view`, `notion-move-pages`. Match these operations to the host catalog, allowing underscores instead of hyphens. Use only fields in the current schema.

## Where the page goes

- If the user named a place ("in my Research page", "in the Broadcast teamspace"), find it with `notion-search` and create the page with that `parent`.
- If they named none, create it with `creation_mode: "draft"` (a private page at the workspace level), don't ask where first, and say in your first update that it's private and you can move it with `notion-move-pages` once they name a destination.
- After creating it, share its URL and use `notion-page-view` with its `page_id` if available.

## Create and fill

- **Skeleton.** One `notion-create-pages` call with `allow_async: false` (the next calls need the page). The title goes in `properties.title`, never in the content. The first line of content is the byline: `<date start="YYYY-MM-DD" /> · Codex` (use the actual host name). Then one placeholder per section, a gray callout whose bold label carries a unique id and whose text says what's coming:

  ```
  <callout icon="⏳" color="gray_bg">
  **Pendiente · s3-antecedentes** — Antecedentes: qué existía antes del sujeto
  </callout>
  ```

  Write the label and intent in the report's language. The id (`s1-…`, `s2-…`, `era-1990-1998`) is what makes each placeholder unique for later edits.
- **Copy anchors from the fetch, not from memory.** Notion normalizes what you write: `**bold**` comes back as `<b>bold</b>`, and escapes may appear. So after creating the skeleton, `notion-fetch` the page once and take every `old_str` and `anchor` from that output. An `old_str` copied from what you sent instead of what Notion stored won't match.
- **Fill a section** with `notion-update-page`, `command: "update_content"`, one section per call: `old_str` is the whole placeholder callout (opening tag to `</callout>`, as fetched), `new_str` is `## Heading` plus the body. Level-3 subheadings, tables and links all go in the same `new_str`.
- **New section** (a new era, a topic the user asks for): `command: "insert_content"` with a placeholder callout and `position` `before_content`, anchored on the opening of the next section's heading or callout (e.g. `## Situación actual` or the next placeholder's first two lines). Then fill it like the others.
- **Retitle** once the tone is set: `command: "update_properties"`, `properties: {"title": "…"}`.
- **Read the warnings.** `update_content` applies the replacements that matched and reports the others under `warnings` instead of failing. A warning means that section didn't change: re-fetch and redo it.

## Syntax that matters for the report

- **Citations** are ordinary Markdown links, `[outlet, date](url)`, as in every backend. Don't use Notion's `[^URL]` citation form: it doesn't carry the outlet and date the evidence rules ask for, and the sweep and the export look for links.
- **Tables** are pipe tables; escape a literal `|` in a cell as `\|`. Cells are inline-only.
- **Literal angle brackets** in text (a quoted tag, `<fin de transmisiones>`) must be escaped as `\<…>`, or Notion reads them as tags.
- **Quotes** from sources go in `> ` blockquotes or inline quotation marks, original language first, then the translation, as in `SKILL.md`.
- Never write other HTML (`<div>`, `<sup>`, `<details>`): it's saved as literal text.
- Plain headings can't hold children; that's fine for this report, which uses `##` and `###` with body blocks after them.

## The timeline

Draw the timeline as a fenced `mermaid` code block, which Notion renders as a diagram:

````
```mermaid
timeline
    title <the finding, as the title>
    1989 : Otorgamiento de la concesión
    1998 : Venta fallida
    2019 : Revocación
```
````

Keep labels short (one line each), put several events in one year as `1998 : first : second`, and group eras with `section <name>` if there are many. You can't screenshot the page from here, so in the update where you announce the timeline, tell the user in one line that it's a Mermaid block and ask them to say if it shows as code or doesn't render; if `timeline` doesn't render in their workspace, replace it with a `flowchart LR` of the same dates.

## Fix without breaking

- **The user edits at the same time.** There's no revision counter. The guard is exact matching: re-fetch the section right before editing it, and build `old_str` from that fetch. If they changed the passage meanwhile, your replacement doesn't match, comes back as a warning, and nothing of theirs is overwritten: re-fetch and redo the change on what's there.
- **Make the smallest edit.** Prefer `update_content` on the passage you're changing. Avoid `replace_content` (it rewrites the whole page, can clobber the user's simultaneous edits and, with subpages, fails or deletes them); use it only if the user asks for a rebuild.
- **Rewriting a "scrawny" section:** one `update_content` whose `old_str` runs from the section's `## ` heading to the end of its last block and whose `new_str` is the full new version. If the section is long, split it into several replacements by subheading, all in one call.
- **Adding to the Sources list:** `insert_content` with `after_content` anchored on the list's last `- ` line; the new items land at that item's nesting level. Group headings in the Sources section are `###`, so new groups go before the next `###` with `before_content`.
- **Unique anchors:** if a line repeats on the page (two "Fuentes" mentions, two identical table rows), extend the anchor to an earlier unique line for `after_content`, or into the following lines for `before_content`.
- **Moving duplicated text:** replace the repeated passage with a one-line cross-reference ("see the Era 2 section") and adjust the subheading if it no longer fits.
- **Long pages:** `notion-fetch` reports `truncated`, `unknown_block_count` and `unknown_block_ids`. If the page came back truncated, you haven't read the whole doc: fetch the missing blocks before the sweep.

## Sweeping the whole doc

- Before the sweep, `notion-fetch` the page and save the content to `research/doc-snapshot.md`. The sweep reviewer reads that file (see step 8 in `SKILL.md`), and you grep it to find every mention of a name, date or figure across sections, and to confirm nothing was left behind after a merge.
- Re-fetch each section right before editing it: by the time you get there, the user may have touched it. Refresh the snapshot after the sweep.

## Comments

- The closing comment goes with `notion-create-comment` on the page, anchored on the passage the open question is about with `selection_with_ellipsis` (about ten characters from each end of a passage inside one block, joined by `...`), in the report's language.
- Notion comments don't wake this session. If the user leaves comments, read them when they ask (`notion-get-comments`, or `notion-fetch` with `include_discussions: true` to see where they're anchored), and otherwise take edits in chat.

## Snapshot and NotebookLM export

Use `notion-fetch` to read the full page before review and again for any final export. Check for truncation, retrieve missing sections in order and run `scripts/notion_to_md.py` on the saved output to get plain Markdown: it turns `<b>`/`<i>`/`<s>` into Markdown emphasis, date mentions into dates, drops callout wrappers and the page envelope, and leaves links, tables and the Mermaid block untouched. Check the result for leftover tags (`grep -n '<[a-z]' file.md`) before saving the snapshot or packaging the export.
