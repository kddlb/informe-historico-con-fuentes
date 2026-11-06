# Sources and tools

Tool names in this table are short names. The full name (with the server prefix) is resolved at the start, preferring the claude.ai account connector over the local install; see "Requirements" in `SKILL.md`.

The connector versions of `firecrawl_search` and `firecrawl_scrape` require an `objective` parameter: one sentence with what the user is trying to achieve ("reconstruct the history of the channel 2 concession in Antofagasta"). Reuse the same sentence across every call in the report. `firecrawl_gov_search` only covers US government sources; for agencies in other countries, use `firecrawl_search` with `includeDomains` (e.g., `cntv.cl`).

## Tool by kind of source

| Need | Tool | Notes |
| --- | --- | --- |
| Discover sources | `firecrawl_search` (`sources: ["web"]`, `domainTools: false`) | Add `sources: ["news"]` for recent events and `categories: ["pdf"]` for minutes and resolutions. Fallback: Exa connector (`web_search_exa`), then WebSearch. |
| Read a page | `firecrawl_scrape` with `formats: ["markdown"]` | If the page is huge, use `formats: ["query"]` with `queryOptions.mode: "directQuote"` and a prompt asking for the exact quotes. |
| Official PDF (minutes, resolutions) | `firecrawl_scrape` with `parsers: ["pdf"]` | With `query` you can pull rows out of a technical table without reading the whole PDF. |
| PDF archived on Wayback | `curl` the `id_` variant (`https://web.archive.org/web/<ts>id_/<url>`), then `pdftotext` | The Wayback viewer blocks the parser. If the PDF is scanned, run it through `tesseract` OCR and warn that accents may be off. |
| Dead news article | Wayback: `https://archive.org/wayback/available?url=...`, then `curl` the `id_` variant and extract the text in Python | Worked for El Mercurio, La Tercera, Emol and Publimetro. |
| Printed newspaper page (image viewer) | Scrape the archived edition with `formats: ["links"]`, then download the page image (`.../pages/img/big/<ID>.jpg`) | Link order gives the page number. Read the image with Read. In a past report, this recovered La Segunda of 25 Jul 2017, p. 21. |
| Video (YouTube) | YouTube server: `youtube_get_video`, `youtube_get_transcript` (`lang: "es-orig"` or the spoken language's `-orig` track, `format: "timestamped"`), `youtube_get_comments` | Auto transcripts don't identify speakers. What comments say is cited as comments. Page the transcript with `start_seconds` and `end_seconds`. If unsure which language to request, `youtube_list_captions` is cheap. `youtube_get_contact_sheet` shows what's on screen (title cards, credits, lower thirds). `youtube_transcribe` is billed per minute of audio: use it only when there are no usable captions, and tell the user first. |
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
