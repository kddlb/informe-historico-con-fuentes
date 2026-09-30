# Trabajar el informe en Claude Docs

Lee también la guía del conector (`guide` con `topic.index`, `topic.editing` y `topic.diagram`). Esto resume lo que en la práctica evitó errores.

## Crear y llenar

- Crea el doc con un `batch` que tenga el título, el byline `<?claude block asof?> · <?claude block me?>` y un bloque `pending` por sección, con un `intent` que diga qué viene. Ábrelo con `Artifact` `open` en la llamada siguiente.
- Llena una sección por `update`: un `replace` del bloque `pending` (por id) con `## Título` y el cuerpo, `"as":"markdown"`.
- Para una sección nueva, primero inserta un bloque `pending` (`insert` `side: "after"` del bloque anterior) y después llénalo.
- La línea de tiempo es un widget `claude.Visualize` con las fechas en `sources.rows`, siguiendo el ejemplo del timeline de `topic.diagram`. Después mírala con `read` `payload.kind: "screenshot"`, y corrige el título con el brazo `text` por id. Otros cambios de código se hacen con `draft-edit` más `publish`.

## Corregir sin romper

- **El usuario edita al mismo tiempo.** Si el `rev` salta más de lo que tú escribiste, lee `view` `sinceRev` antes de reemplazar bloques enteros. Los guardas (`ifHash` más `ifRev`) protegen su texto: si fallan, relee y rehace el cambio sobre lo que hay.
- **`"as":"text"` no crea enlaces.** Si metes `[texto](url)` con `as: text`, queda literal. Para agregar o cambiar enlaces, reemplaza el bloque entero con `as: markdown`, reescribiéndolo completo desde una lectura `view` `parentId` y conservando todos los enlaces existentes.
- **Reescribir secciones "escuálidas":** inserta la versión nueva antes del primer bloque de la sección y borra los bloques viejos en la misma llamada (`delete` con ids y `ifRev` del ack que los creó).
- **Ítems en la lista de fuentes:** insertar markdown `- ...` después de un `listItem` puede crear una sublista anidada. Inserta después del último `listItem` de la lista y, si quedó anidado, usa `move` con los ids de los ítems nuevos `side: "after"` del ítem hermano.
- **Frases de reemplazo:** con `find` más `as: text`, la frase que queda tiene que calzar con lo que viene después. Revisa el ack o haz una búsqueda (`kind: "search"`) si reemplazaste media oración.
- **Mover texto duplicado:** borra el bloque repetido, deja una remisión y cambia el subtítulo si ya no calza con lo que queda.

## Comentarios

- Deja un solo comentario propio al cerrar, anclado en la duda principal.
- Los comentarios dirigidos a Claude (con @claude o "Send to Claude") despiertan la sesión si el artifact está vigilado y armado (compruébalo con `ArtifactComments` `watch` sin url). Los demás no llegan. Si el usuario prefiere pedir las ediciones por chat, respétalo.
