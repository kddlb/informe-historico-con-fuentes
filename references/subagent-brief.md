# Brief template for an era subagent

Launch one `general-purpose` agent per era, all in the same message. Fill in what's in brackets. Write the brief in the report's language (the language of the prompt that summoned the skill), so the agent's delivery comes back in that language; the template below is in English only for reference.

```
Research (in [language]; today is [date]) [subject], era [X]: [year range].

Topics:
1. [a concrete question, with names and dates you already know as anchors]
2. [...]
(Include the premises to verify, phrased as questions: "did the 1998 sale go through?", not "the 1998 sale".)

Another agent covers [other eras or topics]; don't research them.

Tools: load exactly these with ToolSearch "select:[full names, comma-separated]". They are the account connectors, chosen over the local installs; don't look for other variants.
- Three search engines, used side by side (see "Searching" below):
  - [full name of firecrawl_search] (sources ["web"], domainTools false): precise searches with quoted names, site: or includeDomains on an agency's domain, categories ["pdf"] for minutes and resolutions, sources ["news"] for press.
  - [full name of web_search_exa]: semantic searches; describe the page you wish existed (a retrospective, a forum thread with former staff, a fan wiki) instead of typing keywords.
  - WebSearch (built in): short plain queries for broad anchoring and mainstream or current press.
- [full name of firecrawl_scrape] to READ every source you cite (parsers ["pdf"] for PDFs). Fallback for reading: [full name of web_fetch_exa] with maxCharacters raised well above its 3,000 default, then WebFetch (it summarizes, so double-check any quote it gives you).
  firecrawl_search, firecrawl_scrape and web_search_exa all require `objective`; always use: "[the report's goal in one sentence]".
- [full names of youtube_get_transcript and youtube_get_comments], if the era has YouTube video.
- [full names of tiktok_get_video, tiktok_transcribe, tiktok_get_comments and tiktok_get_contact_sheet], if the era has TikToks. Never pass a TikTok URL to a youtube_* tool. tiktok_transcribe is billed per minute: transcribe only the TikToks you'll cite; if a TikTok is music with text on screen, read it with the contact sheet instead.
- For PDFs or articles on Wayback: curl the id_ variant, then pdftotext, or tesseract if scanned.
If a tool fails twice in a row, stop using it (a search engine's share goes to the other two) and note it in your open questions.
Suggested sources: [agencies, newspapers, archives, specialized wikis].

Searching: spread your searches across the three engines; each has its own index, and the sources this report needs hide in different ones.
- Open with [Firecrawl | Exa | WebSearch, rotating by era], then route by strength: Firecrawl for documents and precise names, Exa for testimonies and long-tail pages, WebSearch for press and quick anchors.
- Keep the load roughly even: if one engine has run more than half your searches so far, send the next ones to the other two.
- Search every premise in this brief, and every disputed date or figure, on at least two engines before calling it confirmed or false.
- When a search comes back thin, rephrase it in the next engine's idiom (operators for Firecrawl, a page description for Exa, a few plain words for WebSearch); don't paste the same string.
- A search result, Exa highlights included, is a lead: open and read the page before citing it.

Save everything under [cwd]/research/:
- every source read in research/sources/[topic]/<slug>.md, with URL and access date at the top;
- your delivery in research/[topic].md.

Rules:
- Every claim carries the URL you actually read.
- Prefer primary sources or press from the time over Wikipedia, and flag anything that only comes from Wikipedia.
- Flag contradictions between sources; don't resolve them silently.
- Flag your inferences as inferences.
- Keep quotes in their original language.
- Write the narrative in a neutral register, whatever the report's tone: the tone is set by the final writing, not by the research.

Delivery (in the file and in your final reply):
(a) chronology: date | event | URL(s);
(b) detailed narrative (10–18 paragraphs) with inline [URL] citations;
(c) juicy findings: surprising or little-known facts; [if the tone isn't Serious, add:] also documented ironies, contradictions and anecdotes (a promise and its documented breach, two official versions that don't add up) and the liveliest verbatim quotes, each with its URL and told exactly as the source tells it, without embellishment;
(d) open questions and contradictions, and sources you couldn't read; list separately the events at the edges of your era (which another agent may also cover) and any premise from this brief that you found false, so the final sweep can reconcile them;
(e) search tally: how many searches each engine ran, which engine first surfaced each key source, and any engine that kept coming back empty or failed.
If any premise in this brief doesn't hold, say so at the top.
```

If the user asks for a new topic during research, launch another agent with the same template, scoped to that topic. If they ask to change something for agents already running (e.g., "save everything in cwd"), use SendMessage with each agent's ID, and warn that sources read before the change may not have been saved.
