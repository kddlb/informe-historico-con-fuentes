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
- [full name of firecrawl_search] to discover sources.
- [full name of firecrawl_scrape] to READ every source you cite (parsers ["pdf"] for PDFs).
  Both require `objective`; always use: "[the report's goal in one sentence]".
- [full names of youtube_get_transcript and youtube_get_comments], if the era has video.
- For PDFs or articles on Wayback: curl the id_ variant, then pdftotext, or tesseract if scanned.
- Fallback: [full names of web_search_exa and web_fetch_exa], then WebSearch/WebFetch.
If a tool on the list fails twice in a row, switch to the fallback and note it in your open questions.
Suggested sources: [agencies, newspapers, archives, specialized wikis].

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
(d) open questions and contradictions, and sources you couldn't read.
If any premise in this brief doesn't hold, say so at the top.
```

If the user asks for a new topic during research, launch another agent with the same template, scoped to that topic. If they ask to change something for agents already running (e.g., "save everything in cwd"), use SendMessage with each agent's ID, and warn that sources read before the change may not have been saved.
