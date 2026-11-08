---
name: informe-historico-con-fuentes
description: Researches and writes a complete, sourced historical report from the web (the history of a company, a TV channel, a radio station, a broadcast concession, an institution, a place, a project or a person), with one subagent per era, verified primary sources, a local source archive and a Claude Docs doc filled section by section. Use it whenever the user asks for "the full history of…", "a sourced report on…", "dig up everything about…", "how did X end up as Y", a documented timeline, or wants to reconstruct what happened to something over years or decades — in any language, e.g. "la historia completa de…", "un informe con fuentes sobre…", "investiga todo sobre…", "cómo llegó X a Y" — even if they don't say "report" or "skill". Also applies when the user already has such a report in progress and asks to add sections, verify a fact or keep pulling a thread.
---

# Sourced historical report

This skill captures a proven method: a doc visible from minute one, a short plan, parallel research by era, verification against primary sources, dense section-by-section writing, and a final sweep of the whole doc that heals the seams parallel research leaves, with the user contributing facts and corrections along the way.

The typical user knows the subject well, reads the doc while it's being written, and will bring leads of their own ("the UTE was going to get channel 11", "the Rumpy read it on air", "look up RIDA"). Treat them as a co-researcher: their leads are valuable hypotheses to verify and integrate with a source — not orders to copy, nor rumors to dismiss.

## Language

These instructions are in English, but the report is not. Work in the language of the prompt that summoned the skill: the doc (title, headings, body), the chat updates and questions (including the tone question), the comment you leave at the end, and the briefs you write for subagents (so their deliveries come back in that language too). If the user later switches language or asks for the report in another one, follow them.

Quotes from sources stay in their original language, because the exact wording is the evidence. When the report's language differs from the quote's, give the original and a translation right after it ("…", in English: "…"). Proper names, outlet names, institution names and legal titles stay as they are, explained in the report's language the first time they appear.

## Requirements (check right after creating the doc)

The skill searches the web with three engines used side by side (see "Search mix" below): the built-in **WebSearch**, **Firecrawl** (`firecrawl_search`, and `firecrawl_scrape`, the main tool for reading pages and PDFs) and **Exa** (`web_search_exa`, `web_fetch_exa`). It also needs the **YouTube** server (ytmcp), which covers YouTube (`youtube_get_video`, `youtube_get_transcript`, `youtube_get_comments`) and TikTok (`tiktok_get_video`, `tiktok_transcribe`, `tiktok_get_comments`, `tiktok_get_user`, `tiktok_get_contact_sheet`), and the **Claude Docs** connector. On the command line it uses `pdftotext`, `pdftoppm` and `pdfimages` (poppler), `tesseract` with the `spa` language pack (or whichever language the sources are in), `yt-dlp` and `jq`. `tsanalyze` (TSDuck) is optional. What to install is in `INSTALL.md`.

### Prefer the account connectors

Each service can exist in two forms: as a connector on the user's claude.ai account (running in Anthropic's cloud) or as an MCP server installed locally with `claude mcp add`. Always use the account connector when it exists. It's available on every surface where the user opens Claude (Claude Code, claude.ai, desktop), doesn't depend on their machine being on or on a local `/mcp` login, and it's the variant the user maintains. The local install is the fallback.

Full tool names vary with where the session runs and how the connection was added: Firecrawl may appear as `mcp__Firecrawl__firecrawl_scrape` or `mcp__firecrawl__firecrawl_scrape`, and YouTube as `mcp__YouTube_unofficial__…` or `mcp__ytmcp__…`. So don't load tools with `select:` and a guessed prefix — if the prefix is wrong, nothing loads and the work silently collapses onto WebSearch alone, which defeats the search mix. Instead:

1. Search ToolSearch by tool name: `firecrawl_search firecrawl_scrape`, `youtube_get_transcript youtube_get_comments`, `tiktok_get_video tiktok_transcribe tiktok_get_comments`, `web_search_exa web_fetch_exa`. The TikTok tools live on the same server as the YouTube ones, so they share its prefix; if the YouTube tools load but the TikTok ones don't, that server is an older ytmcp build: tell the user, and fall back to `yt-dlp` for TikTok.
2. If a service shows up twice, pick the one that is **not** the local install. The local installs from `INSTALL.md` are named `firecrawl` and `ytmcp`, lowercase; local Exa is the `exa` plugin (skills `exa:search`, `exa:exa-agent`), which ranks below the Exa connector.
3. Note the full names you picked and pass them in each subagent's brief, so they load exactly those with `select:` without searching again or picking the local variant.

Check the command-line tools with `command -v` (or `where` on Windows).

### If something is missing

Tell the user what's missing. If it's a connector, it's most likely not enabled under claude.ai → Settings → Connectors; tell them which one. If the session is Claude Code and only the local variant exists, a newly added local server only appears after restarting and authenticating with `/mcp`. For command-line tools, show them the commands from `INSTALL.md` for their system, and don't install packages on their machine yourself. Meanwhile, carry on with what's available.

If one of the three search engines is missing, spread the searches across the two that remain and say so in your first update; with only one left, the report still gets made, but tell the user its coverage is narrower.

If a connection drops mid-work (say, YouTube asks to sign in again), first try the other variant of the same service, if there is one. Then use the fallback: `yt-dlp --write-auto-subs` for YouTube; for TikTok, `yt-dlp` for metadata and the video file, with no transcript (TikTok has no captions to download); `web_fetch_exa`, then WebFetch, for reading pages. A search engine that fails twice in a row leaves the rotation for the rest of the job, and its share goes to the other two. Without the right OCR language pack, accents and special letters (ñ, á) get mangled: check figures against the page image.

## Search mix

Searches are spread across WebSearch, Firecrawl and Exa instead of funnelling through one engine. The reason is coverage, not politeness to the APIs: each engine has its own index and ranking, and historical reports live in the long tail (a regional paper's dead article, a 2006 forum thread, a regulator's PDF) where one engine's blind spot is another's first result. Spreading also keeps any one service's rate limits and credits from becoming the bottleneck when several subagents run at once.

Four rules, applied by you and by every subagent:

1. **Route by strength.** Each kind of question has an engine that's best at it: Firecrawl for precise, operator-driven searches (quoted names, `site:`, `includeDomains` on an agency's domain, `categories: ["pdf"]` for minutes and resolutions); Exa for semantic searches that describe the page you wish existed (a retrospective, a fan page, a forum thread where former staff tell what happened); WebSearch for broad anchoring, mainstream press and the current situation. The routing table is in `references/sources-and-tools.md`.
2. **Rotate.** Beyond routing, keep the load roughly even: if one engine has run more than half of your searches so far, send the next ones to the other two, even for questions where it would be the obvious pick.
3. **Triangulate what matters.** Every premise from the plan, every disputed date or figure, and every fact the user brings gets searched on at least two engines before you call it confirmed or dead. A premise that only one index supports is exactly the kind that collapses.
4. **Rephrase in each engine's idiom; don't repeat the string.** When a search comes back thin, carry the question to the next engine in the form it understands: keywords and operators for Firecrawl, a description of the ideal page for Exa, a short plain query for WebSearch.

Two things don't change. A result from any engine, including Exa's clean highlights, is a lead, not a source: the page still gets opened and read (see "Nothing unread" under the evidence rules). And reading stays with `firecrawl_scrape` first, because it handles PDFs and huge pages best; the mix is about discovery.

## Workflow

### 1. Doc first

If the Claude Docs connector is available, the first call of the job creates the doc, before any search or plan (if the connector's tools are deferred, loading them is the only thing that comes before). The user wants to watch it fill from minute one, and the connector expects the skeleton before anything else. Use a neutral provisional title (it gets retitled once the tone is set in step 2), the byline, and one `pending` block per section of this base structure:

1. Summary (the lead: the answer in 3 to 5 sentences)
2. Timeline (a drawn diagram, not a table)
3. Background (what existed before the subject)
4. One section per era (no cuts yet: a single "Eras" `pending` is enough)
5. Current situation (what's happening now)
6. Sources, grouped by type, with access date

Open it with the Artifact tool's `open` action. Then check the requirements, and read `references/claude-docs.md` before editing: it lists the connector pitfalls that have already cost broken edits.

### 2. Tone (the first question)

Right after the skeleton is up, ask with AskUserQuestion how serious the report should be, because the tone decides the title, the summary and the voice of every section. If there are other scope questions, they go in the same call. The question makes clear that **less serious doesn't mean less rigorous**: it changes the voice, not the evidence. For example (asked in the report's language):

> What tone do you want for the report? In all three, every fact carries its source and the evidence rules are the same; what changes is how it's told.

- **Serious:** report register, sober, no editorial commentary. This is the default.
- **Lively:** narrative chronicle, with occasional irony where the facts hand it over.
- **Irreverent:** a chronicle with humor and biting commentary from the narrator, without losing a single fact or a single quote.

Don't ask if the user already set the tone in their request ("tell it with some fun", "formal, it's for university"), or when they're resuming a report in progress: in that case, keep the tone the doc already has. If no one is there to answer, use **Serious** and say so in the first line of your work. Once the tone is set, retitle the doc so the title sounds like it. The rules for each tone are in "Tone" under Writing (step 6).

### 3. Scope and plan (brief)

- Pin down the exact subject. Often it's not the brand but what holds it up: "the concession that started as channel 2 and ended up revoked" is more precise than "Telecanal", and it changes which eras and sources matter.
- Run three quick searches to anchor milestones and dates, one per engine, so the plan doesn't inherit a single index's picture of the subject. If the user asked for a plan (`/plan` or similar), write it and ask for approval. If not, go.
- Split the history into 3 or 4 eras, with topics and suggested sources per era. The natural cuts are changes of owner, name or legal framework.
- List in the plan the premises you'll verify, because they tend to collapse. In a past report, "sold in 1998" turned out to be a failed sale.
- Fit the doc skeleton to the plan: replace the "Eras" `pending` with one per era, fix the title, and add thematic sections you can already see coming (e.g., "how it reached the north").

New sections the user asks for later are inserted as `pending` in their chronological place and filled afterwards.

### 4. Parallel research

Launch one `general-purpose` subagent per era, in a single message. Use the template in `references/subagent-brief.md`, with the full tool names you picked under Requirements, written in the report's language. Each agent:

- saves every source it reads to `research/sources/<topic>/<slug>.md` (in the working directory), with URL and access date at the top;
- saves its delivery to `research/<topic>.md`, with a chronology, a narrative with citations, juicy findings and open questions;
- uses the tools and tricks in `references/sources-and-tools.md`, spreading its searches per "Search mix";
- ends its delivery with a short search tally (searches per engine, and which engine surfaced each key source), so you can see the mix is working and notice an engine that keeps coming back empty.

Give each agent a different engine for its opening searches (era 1 opens on Firecrawl, era 2 on Exa, era 3 on WebSearch, and round again), so agents launched together don't all hit the same service in the same minute.

While they run, don't duplicate their work. If the user adds a new topic, launch another agent dedicated to it and tell the user another agent is covering the rest.

### 5. Juicy findings

As each delivery arrives, tell the user what's surprising in two to five bullets, and keep working without waiting for an answer. If a premise from the plan collapsed, say so explicitly. Corrections like that are part of the report's value.

### 6. Writing

Read the full delivery from the file, not just the summary the agent returns, and write one section per call.

- **Dense and narrative.** The user wants rich sections: names, dates, figures, verbatim quotes and context, organized under level-3 subheadings. If you squeeze a 14-paragraph delivery into 4, the result comes out "scrawny". Carry over almost everything that's verified.
- **Tables only to compare:** figures that disagree across sources, technical parameters, per-city data, charges and rulings. No bullet lists to tell a story.
- **Explain for someone outside the country and the industry.** The first time a person, nickname, acronym or institution appears, say who or what it is in one sentence ("the Rumpy, nickname of Roberto Artiagoitia, a host on…").
- **Each thing once.** Every fact lives in the section it belongs to chronologically. Elsewhere, a cross-reference is enough ("see the Telecanal section"). Before writing a section, check whether you've already told the same thing (owners, rumors, acquisitions) elsewhere.
- **Inline citations**, with `[outlet, date](url)` on first mention and "(outlet, date)" for later ones within the same section.
- **Give the section's reason for being in its first sentence.** In the Serious tone, avoid decorative and editorial phrasing that isn't in the sources. In the other tones, commentary is allowed under the rules below.
- The timeline is drawn at the end as a widget, with dates taken from the rows and a title that states the finding. Look at it with a screenshot before calling it done.

#### Tone

The tone chosen in step 2 governs the narrator's voice. It never governs the facts. An Irreverent report has to survive the same review as a Serious one: if someone crosses out every joke, what's left must be the complete report, with every fact and every quote in place.

- **Humor comes out of the facts; it isn't added to them.** The comedy lives in juxtaposition (two dates that contradict each other, a promise and its documented breach), in word choice, in subheadings, and in the ironies the sources already carry. No facts, quotes, figures, motives or scenes are invented to make a joke land.
- **Fact and commentary are distinguishable at a glance.** The reader must know what the source says and what the narrator thinks. Commentary goes in the narrator's voice, next to the cited fact that supports it, and is never attributed to a source.
- **Figures aren't rounded for effect.** If it's 870,000, it isn't "almost a million". Dates, amounts and counts stay exact in every tone.
- **Inferences are still flagged,** even if with wit ("nobody signed it, but the withdrawals all arrived the same week").
- **Humor punches up.** It laughs at institutions, companies, regulators, decisions and bureaucratic absurdities, not at laid-off workers, victims or private individuals. With real people, mockery targets what they did in public and is documented, never their looks or private lives.
- **The joke doesn't replace the fact.** The density rule still holds: a clever sentence that stands in for three paragraphs of facts is a loss, not a style.
- **Parts that don't change tone:** tables, verbatim quotes, the sources section and the closing comment in the doc stay sober in every tone. The summary can open with a hook, but its 3 to 5 sentences must contain the whole answer.
- **No emoji in the doc,** unless the user asks for them.

For example, the same fact in the three tones:

- **Serious:** "Subtel declared the concession revoked on 14 March 2019, after confirming the signal had not broadcast for more than a year ([Diario Oficial, 2019](url))."
- **Lively:** "Subtel took its time, but it got there: on 14 March 2019 it revoked a concession whose signal had not broadcast for more than a year ([Diario Oficial, 2019](url))."
- **Irreverent:** "More than a year of broadcasting nothing, methodically and with dedication, until on 14 March 2019 Subtel noticed and revoked the concession ([Diario Oficial, 2019](url)). The dedication part is ours; the year off the air is in the decree."

(The example illustrates register; the data are placeholders. In a real report, write it in the report's language.)

### 7. Verify what the user brings

When the user contributes a fact, a link or a correction:

1. Find and read the source, whether theirs or another primary one, searching on at least two engines (rule 3 of "Search mix"). A video is checked through the YouTube server (transcript and comments; for a TikTok, `tiktok_transcribe` and `tiktok_get_comments`, plus `tiktok_get_contact_sheet` when the message is in on-screen text); a forum, by reading the relevant pages; a newspaper page, in the outlet's archive or on the Wayback Machine.
2. Integrate it with its source and its degree of certainty. If only comments or a forum back it, write "according to several comments on the video…" or "according to forum users…".
3. If the source nuances what they said, tell them in one line. Example: "the UTE was going to hire all the evicted staff, not only those who resigned".
4. When something is cited secondhand (a forum reproducing an article), find the original and replace the citation.

### 8. Final sweep

Parallel research leaves seams. Each era agent worked from its own sources without seeing the others, and you wrote the sections one at a time, often out of order, while the user kept adding facts. So the finished doc tends to carry the same handful of defects: one date or figure told two ways in two sections, an event at the border of two eras narrated twice, a person or acronym introduced in a later section but used bare in an earlier one, a premise that collapsed mid-research still standing as fact in a section written before it collapsed, and a summary drafted before the evidence was in. Readers notice these instantly, and each one undermines trust in the rest of the report. So once every section is written and the user's contributions are in, sweep the whole doc before wrapping up.

**Get a second pair of eyes.** Launch one `general-purpose` subagent that hasn't written anything, with the doc's link, the path to `research/` and the checklist below, in the report's language. It reads the whole doc top to bottom and returns a list of findings, each with the section, the exact passage and the fix it proposes; it doesn't edit the doc. You wrote the sections, so you read what you meant to write; a fresh reader sees what's actually there. While it runs, build your own fact ledger in `research/sweep.md`: every date, figure, name, title and ownership claim in the doc, with its section and its source, sorted by subject and then date. Conflicts that are invisible across ten sections line up in a sorted table.

**What to look for:**

- **Contradictions.** The same date, amount, count, name spelling, role or owner given differently in two places, including the summary, the timeline and the tables. Resolve each one against the saved sources in `research/sources/`, not against whichever section sounds more confident. If the sources themselves disagree, the evidence rules apply: show both versions with their sources in the section where the fact lives, say which looks more solid and why, and make every other mention agree with that. If settling it needs a source nobody has read, search for it on two engines, as in rule 3 of "Search mix".
- **Repetitions.** The same event, owner change, rumor or anecdote told in more than one section, usually at an era boundary where two agents both covered it. Keep the fullest version in its chronological home, merge in any detail the other copy had that this one lacks, and replace the other copy with a cross-reference.
- **Redundancies.** Background re-explained in several sections, a person, nickname, acronym or institution introduced twice, or introduced after its first appearance in reading order. The introduction goes to the first appearance in the final order; later mentions use the short form.
- **Seams.** Events that fall between two eras and that neither section covers, jumps in time with no transition, and a section that assumes something the reader hasn't been told yet.
- **Stale claims.** Anything still standing on a premise that collapsed later, and wording that predates a correction from the user or a later finding.
- **Summary and timeline.** The summary still answers the question with the facts as they finally stand, and every date in the timeline matches the body.
- **Citations and sources.** The same outlet is named the same way throughout, each section's first mention of a source carries the full link, and every cited URL appears in the Sources section.
- **Tone drift.** In a report of any tone, the sections should sound like one narrator, not like four agents.

**Fixing.** Work section by section, following "Fix without breaking" in `references/claude-docs.md`; the user may still be editing. Moving or merging text must not lose a fact, a quote or a link: carry every verified detail over to the surviving copy. Then tell the user in chat what the sweep changed, in two to five bullets: contradictions found and how they were settled first, then the cleanups in aggregate ("merged three duplicated passages about the 1998 sale into the Era 2 section"). A contradiction you couldn't settle with sources stays visible in the text and is a candidate for the closing comment.

If the user later asks for new sections or brings new facts (steps 3 and 7), run a sweep scoped to the new material: check it against the rest of the doc for the same defects before you call it done.

### 9. Wrap-up

- Sources section grouped by type (the sweep already checked that every cited URL is in it): official and regulatory documents, other bodies, press by outlet, and secondary and audiovisual references. Add every new source that comes in during review.
- Leave a single comment in the doc with the most important open question the user needs to settle (e.g., what to do with data that only comes from Wikipedia, or a contradiction the sweep couldn't resolve with sources).
- End with one line: the link to the doc and what the user can do now.

## Evidence rules

These rules exist because a historical report is only worth as much as its sources, and because the user is going to share it. They apply equally in all three tones: the chosen tone relaxes none of them.

- **Hierarchy:** primary document (minutes, resolutions, rulings, financial statements, laws) > press from the time > later press > Wikipedia or fan wikis > forums and comments. Cite the highest level you have. If something is only on Wikipedia, say so in the text ("according to Wikipedia").
- **Nothing unread.** A search-engine snippet is not a source. Open the page and cite what it says.
- **No silent inference.** If you connect two facts (coordinated withdrawals, a "political deal"), flag the connection as inference. And don't fill in data from memory (release years, nationalities, full names) without a source you've read: in a past report, filling in from memory led to confusing the Rumpy with someone else.
- **Show contradictions.** If sources differ on amounts, dates or counts, give a table or a sentence with each version and its source, and say which looks more solid and why.
- **Check tabloid figures against the document.** In a past report, "six inactive signals" turned out to be "six secondary signals with no content", with the main one on air.
- **Soften the wording when evidence is indirect.** "What forum users describe suggests that…; no official source confirms it."

## Reference files

- `references/sources-and-tools.md`: how to route searches across WebSearch, Firecrawl and Exa, which tool to use for each kind of source (scanned PDFs, Wayback, newspaper pages served as images, YouTube, forums) and the tricks that worked.
- `references/subagent-brief.md`: template for each era subagent's brief.
- `references/claude-docs.md`: how to create, fill and fix the doc without breaking links, lists or the user's edits.
