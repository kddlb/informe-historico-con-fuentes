# informe-historico-con-fuentes

Skill de Claude Code para investigar y escribir informes históricos con fuentes verificadas. Trabaja con subagentes por época, guarda un archivo local de fuentes y escribe en un doc de Claude Docs sección por sección.

## Instalación

```sh
git clone git@github.com:kddlb/informe-historico-con-fuentes.git ~/.claude/skills/informe-historico-con-fuentes
```

En Windows, la carpeta es `%USERPROFILE%\.claude\skills\informe-historico-con-fuentes`. Después instala las dependencias según `INSTALACION.md`: los MCP (firecrawl, ytmcp), el plugin exa, el conector Claude Docs y las herramientas de línea de comandos para Debian/Ubuntu, Fedora, Arch, Windows o macOS.

## Contenido

- `SKILL.md`: el flujo, las reglas de evidencia y los requisitos.
- `references/`: herramientas por tipo de fuente, la plantilla del encargo a subagentes y las notas para editar en Claude Docs.
- `INSTALACION.md`: qué instalar en cada sistema.

Se usó por primera vez en el informe sobre la red RIDA y Magic TV (septiembre de 2026).
