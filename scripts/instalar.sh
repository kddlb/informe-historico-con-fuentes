#!/usr/bin/env bash
# Instala lo que necesita el skill informe-historico-con-fuentes en macOS con Homebrew.
# Es idempotente: salta lo que ya está instalado. No guarda claves: los MCP usan OAuth
# y se autentican después con /mcp dentro de Claude Code.
#
# Uso:  bash scripts/instalar.sh            # todo
#       bash scripts/instalar.sh --solo-cli # solo herramientas de línea de comandos
#       bash scripts/instalar.sh --solo-mcp # solo servidores MCP y plugins

set -euo pipefail

solo_cli=false; solo_mcp=false
case "${1:-}" in
  --solo-cli) solo_cli=true ;;
  --solo-mcp) solo_mcp=true ;;
esac

ok()   { printf '  \033[32m✓\033[0m %s\n' "$1"; }
hace() { printf '  \033[33m→\033[0m %s\n' "$1"; }
falla(){ printf '  \033[31m✗\033[0m %s\n' "$1"; }

instalar_cli() {
  echo "Herramientas de línea de comandos"
  if ! command -v brew >/dev/null; then
    falla "Homebrew no está instalado (https://brew.sh). Instálalo y vuelve a correr el script."
    return 1
  fi
  # comando → fórmula de Homebrew
  local pares=(
    "pdftotext:poppler"   # pdftotext, pdftoppm, pdfimages
    "tesseract:tesseract" # OCR de PDF escaneados
    "yt-dlp:yt-dlp"       # subtítulos de YouTube cuando ytmcp no está
    "jq:jq"
    "gh:gh"
    "tsanalyze:tsduck"    # opcional: analizar capturas de TV digital (MPEG-TS)
  )
  for par in "${pares[@]}"; do
    local cmd="${par%%:*}" formula="${par##*:}"
    if command -v "$cmd" >/dev/null; then ok "$cmd"; else hace "brew install $formula"; brew install "$formula"; fi
  done
  # Modelo de español para tesseract (sin él, el OCR confunde acentos y ñ)
  if tesseract --list-langs 2>/dev/null | grep -qx spa; then
    ok "tesseract: idioma spa"
  else
    hace "brew install tesseract-lang (idioma spa)"; brew install tesseract-lang
  fi
}

instalar_mcp() {
  echo "Servidores MCP y plugins de Claude Code"
  if ! command -v claude >/dev/null; then
    falla "No encuentro el comando claude (Claude Code)."
    return 1
  fi
  local lista; lista="$(claude mcp list 2>/dev/null || true)"

  # nombre → URL (HTTP, con OAuth)
  local servidores=(
    "firecrawl|https://mcp.firecrawl.dev/v2/mcp-oauth"  # búsqueda y lectura de páginas y PDF
    "ytmcp|https://ytmcp.losnoco.net/mcp"               # transcripciones y comentarios de YouTube
  )
  for s in "${servidores[@]}"; do
    local nombre="${s%%|*}" url="${s##*|}"
    if grep -q "^$nombre:" <<<"$lista"; then
      ok "MCP $nombre"
    else
      hace "claude mcp add --scope user --transport http $nombre $url"
      claude mcp add --scope user --transport http "$nombre" "$url"
    fi
  done

  # Exa: respaldo de búsqueda, viene como plugin oficial
  if grep -q "plugin:exa:exa" <<<"$lista"; then
    ok "plugin exa"
  else
    hace "claude plugin install exa@claude-plugins-official"
    claude plugin install exa@claude-plugins-official || falla "No pude instalar el plugin exa; instálalo con /plugin."
  fi

  cat <<'EOF'

  Pendiente a mano:
  - Reinicia Claude Code y corre /mcp para autenticar firecrawl y ytmcp (OAuth en el navegador).
  - Claude Docs es un conector de claude.ai, no un MCP local: actívalo en
    claude.ai → Configuración → Conectores. Claude Code lo toma de tu cuenta.
EOF
}

$solo_mcp || instalar_cli
$solo_cli || instalar_mcp
echo "Listo."
