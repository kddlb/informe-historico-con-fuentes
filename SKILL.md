---
name: informe-historico-con-fuentes
description: Investiga y escribe un informe histórico completo y con fuentes a partir de la web (historia de una empresa, un canal, una radio, una concesión, una institución, un lugar, un proyecto o una persona), con subagentes por época, fuentes primarias verificadas, archivo local de fuentes y un doc en Claude Docs que se llena sección por sección. Úsalo siempre que el usuario pida "la historia completa de…", "un informe con fuentes sobre…", "investiga todo sobre…", "cómo llegó X a Y", una cronología documentada, o quiera reconstruir qué pasó con algo a lo largo de años o décadas, aunque no diga "informe" ni "skill". También aplica cuando el usuario ya tiene un informe así en curso y pide agregar secciones, verificar un dato o seguir investigando un hilo.
---

# Informe histórico con fuentes

Este skill sistematiza un método probado: plan corto, doc visible desde el minuto uno, investigación en paralelo por época, verificación contra fuentes primarias y redacción detallada sección por sección, con el usuario aportando datos y correcciones sobre la marcha.

El usuario típico conoce bien el tema, lee el doc mientras se escribe y va a aportar pistas propias ("la UTE iba a tener el canal 11", "lo leyó el Rumpy", "busca RIDA"). Trátalo como coinvestigador: sus pistas son hipótesis valiosas que se verifican y se integran con fuente, no órdenes que se copian ni rumores que se descartan.

## Requisitos (revisar al empezar)

El skill usa dos MCP (**firecrawl**, la herramienta principal para páginas y PDF, y **ytmcp**, para YouTube), el plugin **exa** como búsqueda de respaldo, el conector **Claude Docs** de claude.ai y estas herramientas de línea de comandos: `pdftotext`, `pdftoppm` y `pdfimages` (poppler), `tesseract` con el idioma `spa`, `yt-dlp` y `jq`. `tsanalyze` (TSDuck) es opcional. Qué instalar en cada sistema (Debian/Ubuntu, Fedora, Arch, Windows, macOS) está en `INSTALACION.md`.

Al empezar, comprueba con ToolSearch que existan `mcp__firecrawl__*`, `mcp__ytmcp__*` y el conector de Claude Docs, y con `command -v` (o `where` en Windows) las herramientas. Si falta algo, dile al usuario qué falta y muéstrale los comandos de `INSTALACION.md` para su sistema; no instales paquetes por tu cuenta. Los MCP nuevos solo aparecen tras reiniciar Claude Code y autenticarse con `/mcp`, así que sigue con lo que haya. Si un MCP se desconecta a mitad del trabajo (por ejemplo, ytmcp pide volver a iniciar sesión), usa el respaldo: `yt-dlp --write-auto-subs` para YouTube, WebFetch o Exa para páginas. Sin el idioma `spa`, el OCR confunde acentos y ñ: revisa las cifras mirando la imagen de la página.

## Flujo

### 0. Tono (lo primero que se pregunta)

Antes de crear el doc o investigar, pregunta con AskUserQuestion qué tan serio quiere el informe, porque el tono decide el título, el resumen y la voz de todas las secciones. Si en la misma llamada hay otras dudas de alcance, van juntas. La pregunta deja claro que **menos serio no significa menos riguroso**: cambia la voz, no la evidencia. Por ejemplo:

> ¿Qué tono quieres para el informe? En cualquiera de los tres, cada dato lleva su fuente y las reglas de evidencia son las mismas; lo que cambia es cómo se cuenta.

- **Serio:** registro de informe, sobrio, sin comentario editorial. Es el valor por defecto.
- **Ameno:** crónica narrativa, con ironía ocasional donde los hechos la regalan.
- **Desenfadado:** crónica con humor y comentario mordaz del narrador, sin perder un solo dato ni una sola cita.

No preguntes si el usuario ya fijó el tono en su pedido ("cuéntamelo en buena onda", "formal, es para la universidad"), ni cuando retoma un informe en curso: en ese caso, mantén el tono que ya tiene el doc. Si no hay nadie para responder, usa **serio** y dilo en la primera línea de tu trabajo. Las reglas de cada tono están en la sección "Tono" de la redacción (paso 5).

### 1. Alcance y plan (breve)

- Define el objeto exacto. Muchas veces no es la marca sino lo que la sostiene: "la concesión que empezó como canal 2 y terminó caducada" es más preciso que "Telecanal", y cambia qué épocas y fuentes importan.
- Haz dos o tres búsquedas rápidas para anclar hitos y fechas antes de proponer el plan. Si el usuario pidió plan (`/plan` o similar), escríbelo y pide aprobación. Si no, arranca.
- Divide la historia en 3 o 4 épocas con temas y fuentes sugeridas por época. Los cortes naturales son los cambios de dueño, de nombre o de marco legal.
- Anota en el plan las premisas que vas a verificar, porque suelen caer. Por ejemplo, "vendida en 1998" resultó ser una venta fallida.

### 2. Doc primero

Con el tono ya elegido, y si hay conector de Claude Docs, crea el doc antes de investigar: título (que ya suene al tono elegido), byline y un bloque `pending` por sección. Ábrelo con la acción `open` del Artifact tool. Estructura base (adáptala al tema):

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
- **Da el porqué de la sección en su primera frase.** En tono serio, evita frases decorativas y editoriales que no estén en las fuentes. En los otros tonos, el comentario se permite según las reglas de abajo.
- La línea de tiempo se dibuja al final como widget, con las fechas sacadas de las filas y un título que diga el hallazgo. Mírala con un screenshot antes de darla por buena.

#### Tono

El tono elegido en el paso 0 gobierna la voz del narrador. Nunca gobierna los hechos. Un informe desenfadado tiene que resistir la misma revisión que uno serio: si alguien tacha todos los chistes, lo que queda debe ser el informe completo, con cada dato y cada cita en su lugar.

- **El humor sale de los hechos, no se les agrega.** La comedia está en la yuxtaposición (dos fechas que se contradicen, una promesa y su incumplimiento documentado), en la elección de palabras, en los subtítulos y en las ironías que las fuentes ya traen. No hay datos, citas, cifras, motivos ni escenas inventadas para que el chiste funcione.
- **Dato y comentario se distinguen a simple vista.** El lector tiene que saber qué dice la fuente y qué opina el narrador. El comentario va en la voz del narrador, junto al dato citado que lo sostiene, y nunca se le atribuye a una fuente.
- **Las cifras no se redondean por efecto.** Si son 870 mil, no es "casi un millón". Las fechas, los montos y los conteos van exactos en todos los tonos.
- **Las inferencias se siguen marcando,** aunque sea con gracia ("nadie lo firmó, pero los desistimientos llegaron todos la misma semana").
- **El humor apunta hacia arriba.** Se ríe de instituciones, empresas, reguladores, decisiones y absurdos burocráticos, no de trabajadores despedidos, víctimas ni personas privadas. Con personas reales, la burla se dirige a lo que hicieron en público y está documentado, nunca a su físico ni a su vida privada.
- **El chiste no reemplaza al dato.** La regla de densidad sigue valiendo: una frase ingeniosa que sustituye tres párrafos de hechos es una pérdida, no un estilo.
- **Partes que no cambian de tono:** las tablas, las citas textuales, la sección de fuentes y el comentario de cierre en el doc van sobrios en todos los tonos. El resumen puede abrir con gancho, pero en sus 3 a 5 frases tiene que estar la respuesta completa.
- **Sin emoji en el doc,** salvo que el usuario los pida.

Por ejemplo, el mismo hecho en los tres tonos:

- **Serio:** "La Subtel declaró caducada la concesión el 14 de marzo de 2019, tras constatar que la señal llevaba más de un año sin emitir ([Diario Oficial, 2019](url))."
- **Ameno:** "La Subtel tardó en darse cuenta, pero se dio cuenta: el 14 de marzo de 2019 declaró caducada una concesión cuya señal llevaba más de un año sin emitir ([Diario Oficial, 2019](url))."
- **Desenfadado:** "Más de un año transmitiendo nada, con método y constancia, hasta que el 14 de marzo de 2019 la Subtel se percató y declaró caducada la concesión ([Diario Oficial, 2019](url)). Lo de la constancia es nuestro; lo del año sin emitir lo dice el decreto."

(El ejemplo ilustra el registro; los datos son de muestra.)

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

Estas reglas existen porque un informe histórico vale lo que valen sus fuentes, y porque el usuario lo va a compartir. Valen igual en los tres tonos: el tono elegido no relaja ninguna.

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
