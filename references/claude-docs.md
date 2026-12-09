# Working the report in Claude Docs

Also read the connector's guide (`guide` with `topic.index`, `topic.editing` and `topic.diagram`). This file summarizes what actually prevented errors in practice.

## Create and fill

- Create the doc with a `batch` containing the title, the byline `<?claude block asof?> · <?claude block me?>`, and one `pending` block per section with an `intent` saying what's coming. Open it with `Artifact` `open` in the next call. Title, headings and intents go in the report's language.
- Fill one section per `update`: a `replace` of the `pending` block (by id) with `## Heading` and the body, `"as":"markdown"`.
- For a new section, first insert a `pending` block (`insert` `side: "after"` the previous block), then fill it.
- The timeline is a `claude.Visualize` widget with the dates in `sources.rows`, following the timeline example in `topic.diagram`. Then look at it with `read` `payload.kind: "screenshot"`, and fix the title with the `text` arm by id. Other code changes go through `draft-edit` plus `publish`.

## Fix without breaking

- **The user edits at the same time.** If `rev` jumps by more than what you wrote, read `view` `sinceRev` before replacing whole blocks. The guards (`ifHash` plus `ifRev`) protect their text: if they fail, re-read and redo the change on what's there.
- **`"as":"text"` doesn't create links.** If you put `[text](url)` in with `as: text`, it stays literal. To add or change links, replace the whole block with `as: markdown`, rewriting it in full from a `view` `parentId` read and keeping every existing link.
- **Rewriting "scrawny" sections:** insert the new version before the section's first block and delete the old blocks in the same call (`delete` with ids and the `ifRev` from the ack that created them).
- **Items in the sources list:** inserting markdown `- ...` after a `listItem` can create a nested sublist. Insert after the list's last `listItem` and, if it ended up nested, `move` the new items' ids `side: "after"` the sibling item.
- **Replacement phrases:** with `find` plus `as: text`, the resulting phrase has to fit what follows it. Check the ack or run a search (`kind: "search"`) if you replaced half a sentence.
- **Moving duplicated text:** delete the repeated block, leave a cross-reference, and change the subheading if it no longer fits what's left.

## Sweeping the whole doc

- Read the full doc once before changing anything (`read` it as Markdown, or `export` it) and save that text to `research/doc-snapshot.md` for the sweep reviewer; re-read a section right before editing it: by the time you get there, the user may have touched it.
- To find every mention of a name, date or figure across sections, use `kind: "search"` instead of eyeballing; it also confirms nothing was left behind after a merge.
- Merging two passages is a rewrite of the surviving block with `as: markdown` (so the links survive), then a `delete` of the duplicate with a cross-reference left in its place, as in "Moving duplicated text" above.

## Comments

- Leave a single comment of your own at the end, anchored on the main open question, in the report's language.
- Comments addressed to Claude (with @claude or "Send to Claude") wake the session if the artifact is watched and armed (check with `ArtifactComments` `watch` without a url). Others don't arrive. If the user prefers to request edits in chat, respect that.
