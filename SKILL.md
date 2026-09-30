---
name: informe-historico-con-fuentes
description: Investiga y escribe un informe histórico completo y con fuentes a partir de la web (historia de una empresa, un canal, una radio, una concesión, una institución, un lugar, un proyecto o una persona), con subagentes por época, fuentes primarias verificadas, archivo local de fuentes y un doc en Claude Docs que se llena sección por sección. Úsalo siempre que el usuario pida "la historia completa de…", "un informe con fuentes sobre…", "investiga todo sobre…", "cómo llegó X a Y", una cronología documentada, o quiera reconstruir qué pasó con algo a lo largo de años o décadas, aunque no diga "informe" ni "skill". También aplica cuando el usuario ya tiene un informe así en curso y pide agregar secciones, verificar un dato o seguir investigando un hilo.
---

# Informe histórico con fuentes

Este skill sistematiza un método probado: plan corto, doc visible desde el minuto uno, investigación en paralelo por época, verificación contra fuentes primarias y redacción detallada sección por sección, con el usuario aportando datos y correcciones sobre la marcha.

El usuario típico conoce bien el tema, lee el doc mientras se escribe y va a aportar pistas propias ("la UTE iba a tener el canal 11", "lo leyó el Rumpy", "busca RIDA"). Trátalo como coinvestigador: sus pistas son hipótesis valiosas que se verifican y se integran con fuente, no órdenes que se copian ni rumores que se descartan.

## Requisitos (revisar al empezar)

| Qué | Para qué | Cómo se instala |
| --- | --- | --- |
| MCP **firecrawl** (`https://mcp.firecrawl.dev/v2/mcp-oauth`) | Buscar y leer páginas y PDF; herramienta principal | `scripts/instalar.sh`, luego `/mcp` para OAuth |
| MCP **ytmcp** (`https://ytmcp.losnoco.net/mcp`) | Transcripciones, comentarios y contact sheets de YouTube | `scripts/instalar.sh`, luego `/mcp` para OAuth |
| Plugin **exa** (`exa@claude-plugins-official`) | Búsqueda de respaldo | `scripts/instalar.sh` |
| Conector **Claude Docs** de claude.ai | El doc del informe | claude.ai → Configuración → Conectores (no se instala por CLI) |
| `pdftotext`, `pdftoppm`, `pdfimages` (poppler), `tesseract` + idioma `spa`, `yt-dlp`, `jq`, `gh` | PDF, OCR, subtítulos de respaldo | `scripts/instalar.sh --solo-cli` (Homebrew) |
| `tsanalyze` (TSDuck), opcional | Analizar capturas de TV digital | `scripts/instalar.sh --solo-cli` |

Al empezar, comprueba con ToolSearch que existan `mcp__firecrawl__*`, `mcp__ytmcp__*` y el conector de Claude Docs, y con `command -v` las herramientas de línea de comandos. Si falta algo, ofrécele al usuario correr `bash <dir del skill>/scripts/instalar.sh` (pide permiso: instala con Homebrew y agrega MCP a su configuración). Los MCP nuevos solo aparecen tras reiniciar Claude Code y autenticarse con `/mcp`, así que avísale y sigue con lo que haya. Si un MCP se desconecta a mitad del trabajo (por ejemplo, ytmcp pide volver a iniciar sesión), usa el respaldo: `yt-dlp --write-auto-subs` para YouTube, WebFetch o Exa para páginas.

## Flujo

### 1. Alcance y plan (breve)

- Define el objeto exacto. Muchas veces no es la marca sino lo que la sostiene: "la concesión que empezó como canal 2 y terminó caducada" es más preciso que "Telecanal", y cambia qué épocas y fuentes importan.
- Haz dos o tres búsquedas rápidas para anclar hitos y fechas antes de proponer el plan. Si el usuario pidió plan (`/plan` o similar), escríbelo y pide aprobación. Si no, arranca.
- Divide la historia en 3 o 4 épocas con temas y fuentes sugeridas por época. Los cortes naturales son los cambios de dueño, de nombre o de marco legal.
- Anota en el plan las premisas que vas a verificar, porque suelen caer. Por ejemplo, "vendida en 1998" resultó ser una venta fallida.

### 2. Doc primero

Si hay conector de Claude Docs, crea el doc antes de investigar: título, byline y un bloque `pending` por sección. Ábrelo con la acción `open` del Artifact tool. Estructura base (adáptala al tema):

1. Resumen (el lead: la respuesta en 3 a 5 frases)
2. Línea de tiempo (un diagrama dibujado, no una tabla)
3. Antecedentes (qué había antes del objeto)
4. Una sección por época
5. Secciones temáticas que surjan (por ejemplo, "cómo llegó al norte")
6. Situación actual (qué pasa ahora)
7. Fuentes, agrupadas por tipo, con fecha de acceso

Las secciones nuevas que pida el usuario se insertan como `pending` en su lugar cronológico y se llenan después. Lee `references/claude-docs.md` antes de editar: tiene los tropiezos del conector que ya costaron ediciones rotas.

### 3. Investigación en paralelo

Lanza un subagente `general-purpose` por época en un solo mensaje. Usa la plantilla de `references/brief-subagente.md`. Cada agente:

- guarda cada fuente leída en `research/fuentes/<tema>/<slug>.md` (en el directorio de trabajo), con URL y fecha de acceso arriba;
- guarda su entrega en `research/<tema>.md`, con cronología, narrativa con citas, hallazgos jugosos y dudas abiertas;
- usa las herramientas y trucos de `references/fuentes-y-herramientas.md`.

Mientras corren, no dupliques su trabajo. Si el usuario agrega un tema nuevo, lanza otro agente dedicado a ese tema y dile que otro agente cubre el resto.

### 4. Hallazgos jugosos

Cuando llegue cada entrega, cuéntale al usuario en dos a cinco viñetas lo sorprendente y sigue trabajando sin esperar respuesta. Si una premisa del plan cayó, dilo explícitamente. Las correcciones de este tipo son parte del valor del informe.

### 5. Redacción

Lee la entrega completa del archivo, no solo el resumen que devuelve el agente, y escribe una sección por llamada.

- **Denso y narrativo.** El usuario quiere secciones ricas: nombres, fechas, cifras, citas textuales y contexto, organizados con subtítulos de nivel 3. Si comprimes una entrega de 14 párrafos en 4, el resultado queda "escuálido". Traslada casi todo lo verificado.
- **Tablas solo para comparar:** cifras que no coinciden entre fuentes, parámetros técnicos, datos por ciudad, cargos y fallos. Nada de listas de viñetas para contar una historia.
- **Explica a quien no es del país ni del rubro.** La primera vez que aparece una persona, un apodo, una sigla o una institución, aclara quién o qué es en una frase ("el Rumpy, apodo de Roberto Artiagoitia, locutor de…").
- **Una sola vez cada cosa.** Cada hecho vive en la sección que le corresponde por cronología. Donde se necesite en otra parte, basta una remisión ("ver la sección de Telecanal"). Antes de escribir una sección, revisa si ya contaste lo mismo (dueños, rumores, compras) en otra.
- **Cita en línea**, con `[medio, fecha](url)` en la primera mención y "(medio, fecha)" en las siguientes dentro de la misma sección.
- **Da el porqué de la sección en su primera frase.** Evita frases decorativas y editoriales que no estén en las fuentes.
- La línea de tiempo se dibuja al final como widget, con las fechas sacadas de las filas y un título que diga el hallazgo. Mírala con un screenshot antes de darla por buena.

### 6. Verificar lo que aporta el usuario

Cuando el usuario aporte un dato, un enlace o una corrección:

1. Búscalo y lee la fuente, sea la que él dio u otra primaria. Un video se revisa con `ytmcp` (transcripción y comentarios); un foro, leyendo las páginas relevantes; una página de diario, en el archivo del medio o en Wayback.
2. Intégralo con su fuente y con su grado de certeza. Si solo lo respaldan comentarios o un foro, escribe "según varios comentarios del video…" o "según usuarios del foro…".
3. Si la fuente matiza lo que dijo, díselo en una línea. Ejemplo: "la UTE iba a contratar a todo el personal desalojado, no solo a quienes renunciaran".
4. Cuando algo se cite de segunda mano (un foro que reproduce una nota), busca el original y reemplaza la cita.

### 7. Cierre

- Sección de fuentes agrupada por tipo: documentos oficiales y regulatorios, otros organismos, prensa por medio, y referencias secundarias y audiovisuales. Agrega ahí cada fuente nueva que entre durante la revisión.
- Deja un solo comentario en el doc con la duda más importante que el usuario debe resolver (por ejemplo, qué hacer con los datos que solo vienen de Wikipedia).
- Termina con una línea: el enlace al doc y qué puede hacer el usuario ahora.

## Reglas de evidencia

Estas reglas existen porque un informe histórico vale lo que valen sus fuentes, y porque el usuario lo va a compartir.

- **Jerarquía:** documento primario (actas, resoluciones, fallos, estados financieros, leyes) > prensa de la época > prensa posterior > Wikipedia o wikis de fans > foros y comentarios. Cita el nivel más alto que tengas. Si algo solo está en Wikipedia, dilo en el texto ("según Wikipedia").
- **Nada sin leer.** Un fragmento de buscador no es una fuente. Abre la página y cita lo que dice.
- **No infieras en silencio.** Si conectas dos hechos (desistimientos coordinados, un "acuerdo político"), marca la conexión como inferencia. Tampoco completes datos de memoria (años de estreno, nacionalidades, nombres completos) sin una fuente leída. En esta sesión, la memoria confundió al Rumpy con otra persona.
- **Las contradicciones se muestran.** Si las fuentes difieren en montos, fechas o conteos, pon una tabla o una frase con cada versión y su fuente, y di cuál parece más sólida y por qué.
- **Las cifras de prensa sensacionalista se contrastan con el documento.** "Seis señales inactivas" resultó ser "seis señales secundarias sin contenido", con la principal al aire.
- **Suaviza la redacción cuando la evidencia es indirecta.** "Lo que describen los usuarios del foro indica que…; ninguna fuente oficial lo confirma."

## Archivos de referencia

- `references/fuentes-y-herramientas.md`: qué herramienta usar para cada tipo de fuente (Firecrawl, PDFs escaneados, Wayback, páginas de diario en imagen, YouTube, foros) y los trucos que funcionaron.
- `references/brief-subagente.md`: plantilla del encargo para cada subagente de época.
- `references/claude-docs.md`: cómo crear, llenar y corregir el doc sin romper enlaces, listas ni ediciones del usuario.
