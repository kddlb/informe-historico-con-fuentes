# Writing the report in ChatGPT Pages

Use the Pages tools for the report itself. Keep the source archive in the working directory. Look up the operations below by name and follow their current schemas.

## Open the draft

- For a new report, check for create, read and edit access. Use `create_page` with a title, a unique idempotency key and `initial_blocks` containing Markdown strings. Omit Space and parent IDs for a private Page unless the user chose a destination. Preserve the key and payload for any retry of that creation.
- Use the Page title for the report title. Give each section a heading and its own visible placeholder paragraph, for example “Research in progress — ownership changes, 1980–1995”. Translate labels to the report's language.
- For a continuation, read the supplied Page instead of creating one. Follow the inaccessible report rule in `SKILL.md` if the text cannot be retrieved.
- Keep the returned Page ID and link to its URL. When available, call `open_in_codex` with `target: {type: "page", pageId: <id>}` and `placement: "right"`. A display failure does not mean the Page is missing.

## Fill sections and preserve edits

Read the Page in editing view with `read_page`. Keep the current sequence, block IDs, hashes and title hash. Read `list_page_comments` when resuming, before review and when the user flags feedback. Treat factual suggestions as leads to verify.

Use `edit_page` with the observed sequence. Replace a single placeholder using `replace_block_markdown` with its block ID, expected hash and section Markdown. Use `set_title` with the title hash for a provisional title. Preserve any title the user supplied. Insert new sections between observed neighboring blocks. Use Markdown links for citations and keep table content intact.

### Fix without breaking

Refresh the affected blocks before editing. For a small correction use `patch_block_markdown` with an exact, unique passage and the current hash. Submit patches separately from structural changes. Check each operation's result. After a conflict or uncertain save, reread the affected section and apply only outstanding edits. Preserve user changes, links and comments. Ask about conflicting edits that affect the meaning.

## Timeline and wrap-up

Build a dated timeline from verified events. Save editable HTML in `research/timeline.html`. Use `create_page_visualization` with the Page ID, title, HTML, current base sequence and `replace_block` pointing to the timeline placeholder and its hash. Check the result before retrying. If embedding is unavailable, use an accessible diagram attachment or a preformatted vertical timeline with dates, connecting lines and event labels. Verify the displayed result where possible.

For the closing question, use `manage_page_comment` with action `add`, the Page ID, a current block ID and the question as body. If commenting is unavailable, append a short open question note. Share the same Page URL at completion.

## Snapshot and NotebookLM export

Read the complete Page in full view, following any continuation instructions. Confirm the read is complete and the revision stayed stable. Write the title once and serialize content blocks in order as Markdown, preserving headings, tables, quotes and citation URLs. Replace a private timeline embed in the export with the dated events as text. Check the section order and final source links against the Page. Never use a preview as the report.

Save the pre-review text as `research/doc-snapshot.md`. For NotebookLM, repeat the read after corrections and save the final text under the filename in step 10. Keep the live Page unchanged during export.
