# Qué instalar

El skill necesita tres conexiones (dos MCP y el conector de Claude Docs), un plugin de búsqueda y algunas herramientas de línea de comandos. Nada de esto se instala solo: sigue la sección de tu sistema.

## 1. MCP y plugin (igual en todos los sistemas)

En una terminal:

```sh
claude mcp add --scope user --transport http firecrawl https://mcp.firecrawl.dev/v2/mcp-oauth
claude mcp add --scope user --transport http ytmcp https://ytmcp.losnoco.net/mcp
claude plugin install exa@claude-plugins-official
```

Luego abre Claude Code, corre `/mcp` y autentica **firecrawl** y **ytmcp**: se abre el navegador para el OAuth. No hay claves que copiar.

| Conexión | Para qué |
| --- | --- |
| firecrawl | Buscar y leer páginas y PDF. Es la herramienta principal. |
| ytmcp | Transcripciones, comentarios y contact sheets de YouTube. |
| exa | Búsqueda de respaldo. |
| Claude Docs | El doc donde se escribe el informe. Es un conector de claude.ai, no un MCP local: actívalo en claude.ai → Configuración → Conectores y Claude Code lo toma de tu cuenta. |

## 2. Herramientas de línea de comandos

| Herramienta | Para qué | Obligatoria |
| --- | --- | --- |
| `pdftotext`, `pdftoppm`, `pdfimages` (poppler) | Texto e imágenes de PDF | Sí |
| `tesseract` con el idioma español (`spa`) | OCR de PDF escaneados; sin `spa` confunde acentos y ñ | Sí |
| `yt-dlp` | Subtítulos de YouTube cuando ytmcp se desconecta | Sí |
| `jq` | Leer JSON de las API | Sí |
| `gh` | GitHub | Solo para actualizar el skill |
| `tsanalyze` (TSDuck) | Analizar capturas de TV digital (MPEG-TS) | No |

### Debian y Ubuntu

```sh
sudo apt install poppler-utils tesseract-ocr tesseract-ocr-spa yt-dlp jq gh
```

- `yt-dlp` de los repositorios suele estar atrasado, y YouTube rompe las versiones viejas. Si falla, instálalo con `pipx install yt-dlp`.
- `gh` está en Debian 12+ y Ubuntu 23.04+. En versiones anteriores usa el repositorio de GitHub: https://github.com/cli/cli/blob/trunk/docs/install_linux.md
- TSDuck no está en los repositorios; hay `.deb` en https://github.com/tsduck/tsduck/releases

### Fedora

```sh
sudo dnf install poppler-utils tesseract tesseract-langpack-spa yt-dlp jq gh
```

TSDuck no está en los repositorios; hay `.rpm` en https://github.com/tsduck/tsduck/releases

### Arch

```sh
sudo pacman -S poppler tesseract tesseract-data-spa yt-dlp jq github-cli
```

TSDuck está en el AUR: `tsduck`.

### Windows (winget)

```powershell
winget install oschwartz10612.Poppler UB-Mannheim.TesseractOCR yt-dlp.yt-dlp jqlang.jq GitHub.cli
winget install TSDuck.TSDuck   # opcional
```

- El instalador de Tesseract trae el inglés. Para el español, descarga `spa.traineddata` de https://github.com/tesseract-ocr/tessdata y cópialo a la carpeta `tessdata` de la instalación, o elige "Spanish" en el instalador gráfico.
- Revisa que `pdftotext` y `tesseract` queden en el `PATH`: abre una terminal nueva y corre `pdftotext -v` y `tesseract --list-langs`.
- Claude Code en Windows ejecuta los comandos del skill con Git Bash.

### macOS (Homebrew)

```sh
brew install poppler tesseract tesseract-lang yt-dlp jq gh
brew install tsduck   # opcional
```

## 3. Comprobar

```sh
pdftotext -v && tesseract --list-langs | grep -x spa && yt-dlp --version && jq --version
claude mcp list | grep -E 'firecrawl|ytmcp|exa|Claude Docs'
```
