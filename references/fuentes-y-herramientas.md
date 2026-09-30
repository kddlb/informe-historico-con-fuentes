# Fuentes y herramientas

## Herramienta por tipo de fuente

| Necesidad | Herramienta | Notas |
| --- | --- | --- |
| Descubrir fuentes | `firecrawl_search` (`sources: ["web"]`, `domainTools: false`) | Agrega `sources: ["news"]` para hechos recientes. Respaldo: WebSearch, Exa. |
| Leer una página | `firecrawl_scrape` con `formats: ["markdown"]` | Si la página es enorme, usa `formats: ["query"]` con `queryOptions.mode: "directQuote"` y un prompt que pida las citas exactas. |
| PDF oficial (actas, resoluciones) | `firecrawl_scrape` con `parsers: ["pdf"]` | Con `query` se sacan las filas de una tabla técnica sin leer el PDF entero. |
| PDF archivado en Wayback | `curl` a la variante `id_` (`https://web.archive.org/web/<ts>id_/<url>`), luego `pdftotext` | El visor de Wayback bloquea el parser. Si el PDF es escaneado, pásalo por OCR con `tesseract` y avisa que puede haber errores de acentos. |
| Nota de prensa caída | Wayback: `https://archive.org/wayback/available?url=...`, luego `curl` a la variante `id_` y extracción del texto en Python | Funcionó con El Mercurio, La Tercera, Emol y Publimetro. |
| Página de diario impreso (visor de imágenes) | Scrape de la edición archivada con `formats: ["links"]`, y descarga de la imagen de la página (`.../pages/img/big/<ID>.jpg`) | El orden de los enlaces da el número de página. Lee la imagen con Read. Así se recuperó La Segunda del 25-jul-2017, p. 21. |
| Video (YouTube) | `ytmcp`: `youtube_get_video`, `youtube_get_transcript` (`lang: "es-orig"`, `format: "timestamped"`), `youtube_get_comments` | La transcripción automática no identifica voces. Lo que dicen los comentarios se cita como comentarios. Paginar la transcripción con `start_seconds`. |
| Foro con muchas páginas (Fotech y similares) | Scrape de la página 1 con `links` para saber cuántas hay; luego scrape de las últimas páginas con `query` | Anota la fecha de cada post. Si un post reproduce una nota, busca el original. |
| Registro de competencia, regulador, CMF | Buscar en el sitio del organismo (TDLC, FNE, CMF, CNTV o su equivalente) | Las fichas de causas suelen tener varias versiones (`-2`, `-3`). Revísalas todas. |

## Patrones que rindieron

- **Actas del regulador como columna vertebral.** Las actas de sesión y las resoluciones dan fechas exactas, votos, nombres y cifras que la prensa resume mal. Busca el acta del día clave aunque la noticia ya esté.
- **Datos técnicos de las resoluciones.** Direcciones de estudio, planta y estación terrena, potencias, canales y señales distintivas permiten descubrir quién opera de verdad una señal. Una dirección puede coincidir con la de otra empresa: la estación terrena de Telecanal estaba en Bellavista 0990, que es la sede de TVN. Contrasta direcciones y coordenadas con fuentes de la otra empresa.
- **Sociedades espejo.** Cuando cambia el controlador, fíjate si se vende la concesión o las acciones de la sociedad. En el segundo caso el regulador puede no intervenir, y la misma persona jurídica atraviesa décadas.
- **Estados financieros** (CMF o su equivalente): ingresos, pérdidas, patrimonio y acreedores relacionados revelan quién sostiene una empresa.
- **Contexto que el usuario va a preguntar.** Cuando aparece un hecho que sugiere otra historia, como una negociación paralela con otra empresa, el usuario suele querer un párrafo propio. Investígalo con prensa de la época.

## Guardado local

- Cada fuente leída va a `research/fuentes/<tema>/<slug>.md`. Arriba: `URL:` y `Fecha de acceso:`. Abajo: el texto completo o, si es enorme o escaneado, el pasaje relevante transcrito.
- Las imágenes de páginas se guardan con un `.md` al lado que diga medio, fecha, página y URL.
- Las fuentes que se agreguen después de la investigación inicial van a `research/fuentes/adicionales/`.
