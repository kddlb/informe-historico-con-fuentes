# Sources and tools

Tool names in this table are short names. The full name (with the server prefix) is resolved at the start, preferring the claude.ai account connector over the local install; see "Requirements" in `SKILL.md`.

The connector versions of `firecrawl_search`, `firecrawl_scrape` and `web_search_exa` all require an `objective` parameter: one sentence with what the user is trying to achieve ("reconstruct the history of the channel 2 concession in Antofagasta"). Reuse the same sentence across every call in the report. For Exa, the objective can also say which pages should rank first and which to leave out. `firecrawl_gov_search` only covers US government sources; for agencies in other countries, use `firecrawl_search` with `includeDomains` (e.g., `cntv.cl`).

## Discovering sources: the three engines

The rules (route by strength, rotate, triangulate, rephrase) are under "Search mix" in `SKILL.md`. This is the practical side.

| Engine | Best at | How to ask | Watch out |
| --- | --- | --- | --- |
| Firecrawl `firecrawl_search` (`sources: ["web"]`, `domainTools: false`) | Precision: exact names in quotes, an agency's domain via `includeDomains` or `site:`, minutes and resolutions with `categories: ["pdf"]`, recent events with `sources: ["news"]` | Keywords and operators: `"canal 2" concesión Antofagasta site:cntv.cl` | `domainTools: false` keeps Alexandria data-provider matches out of the results; they aren't sources. |
| Exa `web_search_exa` | The long tail that keyword engines rank poorly: retrospectives, fan wikis, blogs, old forum threads, interviews with former staff | Describe the ideal page, not keywords: "a forum thread where former employees of the Antofagasta channel 2 station describe its last year on air" | Its highlights read like content but are excerpts: still open the page. `category:company` and `category:people` exist but rarely help for history. |
| WebSearch (built-in) | Broad anchoring, mainstream and current press, the "current situation" section, a quick sanity check of a date | Short plain queries, 1 to 6 words, narrowing step by step | Snippets are thin; it returns links to open, not text to cite. If the tool has a `mode` parameter, use `standard` and keep `extended` for genuinely hard searches. |

Which engine for which question:

| Question | First engine | Second engine (triangulation or a thin first result) |
| --- | --- | --- |
| A resolution, decree, ruling or session minutes | Firecrawl (`includeDomains` on the agency, `categories: ["pdf"]`) | WebSearch with the agency name and the date |
| Press coverage of a known event | WebSearch | Firecrawl with `sources: ["news"]` or the outlet's domain |
| "What happened to X?" with no known milestone | Exa | WebSearch |
| Testimonies, anecdotes, insider recollections | Exa | Firecrawl with quoted names and `site:` on known forums |
| A premise from the plan or a fact the user brought | Whichever fits from the rows above | A different engine, always |
| Current situation | WebSearch | Firecrawl `sources: ["news"]` |

When the first engine comes up dry, don't paste the same string into the next one: translate it. Firecrawl `"canal 2" Antofagasta "fin de transmisiones"` becomes, for Exa, "a local news article about channel 2 in Antofagasta going off the air, with the date and the reasons", and for WebSearch, `canal 2 Antofagasta cierre`. (The subject is a placeholder; the shape of the translation is the point.)

## Tool by kind of source

| Need | Tool | Notes |
| --- | --- | --- |
| Discover sources | One of the three engines above, by the routing table (TikToks and YouTube videos included: the video servers read videos, they don't search the web for them, apart from `youtube_search`) | Rotate so no engine runs more than half the searches. If an engine fails twice in a row, drop it and spread its share across the other two. |
| Read a page | `firecrawl_scrape` with `formats: ["markdown"]` | If the page is huge, use `formats: ["query"]` with `queryOptions.mode: "directQuote"` and a prompt asking for the exact quotes. Fallback: `web_fetch_exa`, raising `maxCharacters` (the default 3,000 cuts most articles short), then WebFetch. WebFetch passes the page through a summarizing model, so check any quote it returns against another read before citing it verbatim. |
| Official PDF (minutes, resolutions) | `firecrawl_scrape` with `parsers: ["pdf"]` | With `query` you can pull rows out of a technical table without reading the whole PDF. |
| PDF archived on Wayback | `curl` the `id_` variant (`https://web.archive.org/web/<ts>id_/<url>`), then `pdftotext` | The Wayback viewer blocks the parser. If the PDF is scanned, run it through `tesseract` OCR and warn that accents may be off. |
| Dead news article | Wayback: `https://archive.org/wayback/available?url=...`, then `curl` the `id_` variant and extract the text in Python | Worked for El Mercurio, La Tercera, Emol and Publimetro. |
| Printed newspaper page (image viewer) | Scrape the archived edition with `formats: ["links"]`, then download the page image (`.../pages/img/big/<ID>.jpg`) | Link order gives the page number. Read the image with Read. In a past report, this recovered La Segunda of 25 Jul 2017, p. 21. |
| Video (YouTube) | YouTube server: `youtube_get_video`, `youtube_get_transcript` (`lang: "es-orig"` or the spoken language's `-orig` track, `format: "timestamped"`), `youtube_get_comments` | Auto transcripts don't identify speakers. What comments say is cited as comments. Page the transcript with `start_seconds` and `end_seconds`. If unsure which language to request, `youtube_list_captions` is cheap. `youtube_get_contact_sheet` shows what's on screen (title cards, credits, lower thirds). `youtube_transcribe` is billed per minute of audio: use it only when there are no usable captions, and tell the user first. |
| Video (TikTok) | Same server, `tiktok_*` tools: `tiktok_get_video` (description with hashtags, author, posting time, duration, counts, sound), `tiktok_transcribe` (`format: "timestamped"`), `tiktok_get_comments`, `tiktok_get_contact_sheet`, `tiktok_get_user` | Never pass a TikTok URL or ID to a `youtube_*` tool. TikTok has no captions, so `tiktok_transcribe` is the only way to read what is said: it's billed per minute of audio, but TikToks are short and the result is cached per video, so paging it later is free. Transcribe only the videos you'll actually cite, and mention the cost once in your first update. It tells speakers apart but doesn't name them. Music-only videos come back empty: many TikToks carry their message as text overlays, so read those with `tiktok_get_contact_sheet`. The posting time from `tiktok_get_video` is the date to cite. `tiktok_get_user` lists an account's videos newest first, paged with `limit`/`offset`; private accounts return nothing. Comments come in TikTok's ranking; `is_favorited` means the creator liked the comment. There's no TikTok search tool: find videos with the search engines (Firecrawl with `site:tiktok.com` and quoted names, Exa describing the video). A TikTok that reposts a TV clip or a news story is secondhand: find the original broadcast or article and cite that, with the TikTok as where it surfaced. |
| Forum with many pages (Fotech and the like) | Scrape page 1 with `links` to learn how many there are; then scrape the last pages with `query` | Note each post's date. If a post reproduces an article, find the original. |
| Competition registry, regulator, securities regulator | Search the agency's site (TDLC, FNE, CMF, CNTV or their equivalents elsewhere) | Case files often have several versions (`-2`, `-3`). Check them all. |

## Patterns that paid off

- **Regulator minutes as the backbone.** Session minutes and resolutions give exact dates, votes, names and figures that the press summarizes badly. Look for the minutes of the key day even if the news story is already in hand.
- **Technical data in resolutions.** Studio, transmitter and earth-station addresses, power, channels and call signs reveal who actually operates a signal. An address can match another company's: in a past report, Telecanal's earth station turned out to be at Bellavista 0990, TVN's headquarters. Cross-check addresses and coordinates against the other company's sources.
- **Mirror companies.** When control changes, check whether the concession was sold or the company's shares were. In the second case the regulator may not step in, and the same legal entity can span decades.
- **Financial statements** (CMF or its equivalent): revenue, losses, equity and related-party creditors reveal who is keeping a company alive.
- **Context the user will ask about.** When a fact hints at another story, such as a parallel negotiation with another company, the user usually wants a paragraph of its own. Research it with press from the time.

## Saving locally

- Every source read goes to `research/sources/<topic>/<slug>.md`. At the top: `URL:` and `Access date:`. Below: the full text or, if it's huge or scanned, the relevant passage transcribed.
- Page images are saved with a `.md` next to them stating outlet, date, page and URL.
- Sources added after the initial research go to `research/sources/additional/`.
