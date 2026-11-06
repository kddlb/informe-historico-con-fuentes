# Plantilla de encargo para un subagente de época

Lanza un `general-purpose` por época en el mismo mensaje. Rellena lo que está entre corchetes. Escríbelo en el idioma del informe.

```
Investiga (en [idioma]; hoy es [fecha]) [objeto], época [X]: [rango de años].

Temas:
1. [pregunta concreta, con nombres y fechas que ya conoces para anclar]
2. [...]
(Incluye las premisas que hay que verificar, formuladas como pregunta: "¿se concretó la venta de 1998?", no "la venta de 1998".)

Otro agente cubre [otras épocas o temas]; no los investigues.

Herramientas: usa Firecrawl primero (cárgalo con ToolSearch "select:mcp__firecrawl__firecrawl_search,mcp__firecrawl__firecrawl_scrape,mcp__firecrawl__firecrawl_map").
- firecrawl_search para descubrir fuentes.
- firecrawl_scrape para LEER cada fuente que cites (parsers ["pdf"] para PDFs).
- Para PDFs o notas en Wayback: curl a la variante id_, luego pdftotext, o tesseract si es escaneado.
- Respaldo: WebSearch/WebFetch y Exa.
Fuentes sugeridas: [organismos, diarios, archivos, wikis especializados].

Guarda todo en [cwd]/research/:
- cada fuente leída en research/fuentes/[tema]/<slug>.md, con URL y fecha de acceso arriba;
- tu entrega en research/[tema].md.

Reglas:
- Cada afirmación lleva la URL que efectivamente leíste.
- Prefiere fuentes primarias o prensa de la época por sobre Wikipedia, y marca lo que solo venga de Wikipedia.
- Marca las contradicciones entre fuentes; no las resuelvas en silencio.
- Marca tus inferencias como inferencias.
- Escribe la narrativa en registro neutro, sea cual sea el tono del informe: el tono lo pone la redacción final, no la investigación.

Entrega (en el archivo y en tu respuesta final):
(a) cronología: fecha | hecho | URL(s);
(b) narrativa detallada (10–18 párrafos) con citas [URL] inline;
(c) hallazgos jugosos: datos sorprendentes o poco conocidos; [si el tono no es serio, agrega:] incluye también ironías, contradicciones y anécdotas documentadas (una promesa y su incumplimiento, dos versiones oficiales que no cuadran), cada una con su URL y contada tal como está en la fuente, sin adornos;
(d) dudas y contradicciones abiertas, y fuentes que no pudiste leer.
Si alguna premisa del encargo no se sostiene, dilo al principio.
```

Si el usuario pide un tema nuevo durante la investigación, lanza otro agente con la misma plantilla, acotado a ese tema. Si pide cambiar algo a agentes que ya están corriendo (por ejemplo, "guarden todo en cwd"), usa SendMessage con cada ID y avisa que las fuentes leídas antes del cambio pueden no quedar guardadas.
