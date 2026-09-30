# informe-historico-con-fuentes

Skill de Claude Code para investigar y escribir informes históricos con fuentes verificadas. Trabaja con subagentes por época, guarda un archivo local de fuentes y escribe en un doc de Claude Docs sección por sección.

## Instalación

```sh
git clone git@github.com:kddlb/informe-historico-con-fuentes.git ~/.claude/skills/informe-historico-con-fuentes
bash ~/.claude/skills/informe-historico-con-fuentes/scripts/instalar.sh
```

El script instala con Homebrew lo que falte y agrega los MCP en el scope de usuario. Es idempotente: se puede correr de nuevo sin romper nada. Después:

1. Reinicia Claude Code y corre `/mcp` para autenticar **firecrawl** y **ytmcp** (OAuth).
2. Activa el conector **Claude Docs** en claude.ai → Configuración → Conectores.

La tabla de requisitos está en `SKILL.md`, sección "Requisitos".

## Contenido

- `SKILL.md`: el flujo, las reglas de evidencia y los requisitos.
- `references/`: herramientas por tipo de fuente, la plantilla del encargo a subagentes y las notas para editar en Claude Docs.
- `scripts/instalar.sh`: instalación de dependencias y MCP.

Se usó por primera vez en el informe sobre la red RIDA y Magic TV (septiembre de 2026).
