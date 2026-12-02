# 062 - Baja inmediata y enlaces compartidos sin errores

Fecha: 2026-12-02. Estado: implementacion local; aceptacion humana pendiente.
Constitucion: [rectora](../../constitution.md).

Estado: Borrador documental; implementacion local sin aprobacion humana.

## 1. Contexto

La persona usuaria pidio que eliminar la cuenta sea inmediato, sin los 30 dias de plazo, y que lo que se ve despues (avisos, datos nulos) quede controlado. Ademas, al abrir una publicacion compartida el autor aparecia como «?» y sin nombre, tocarlo abria una pantalla de error tecnica (`no routes for location: /provider`) y el perfil compartido se veia distinto al resto de los perfiles.

## 2. Objetivo

Que la baja sea inmediata y clara, y que los enlaces compartidos lleven a pantallas completas, navegables y sin errores tecnicos, sobre el diseno existente.

## 3. Alcance

Hoja y confirmacion de la baja, publicacion y perfil compartidos, datos nulos de prestadores, pagina de ruta no encontrada y boton Volver. Fuera: iOS, la verificacion de enlaces de Android en el dominio y la entrega de imagenes por CDN.

## 4. Requisitos
- FR-001: Pedir la baja elimina la cuenta al instante: la app confirma «Tu cuenta se eliminó» sin plazo, sin opcion de conservarla y sin la leyenda de 30 dias.
- FR-002: La hoja de confirmacion de la baja dice que es inmediata e irreversible, que los pedidos aceptados tambien se cancelan y que se conservan, sin datos personales, los pedidos terminados y las opiniones.
- FR-003: Si la API responde que aun esta terminando de borrar, la app lo dice sin afirmar que ya no queda nada; la sesion se cierra igual.
- FR-004: Las cuentas con baja pedida antes del cambio conservan la pantalla de recuperacion y sus 30 dias.
- FR-005: La publicacion compartida (`/provider/{id}/work/{workId}`) carga a su prestador: muestra su nombre y foto, su nombre y su foto abren su perfil principal, y la pantalla lleva barra de navegacion.
- FR-006: El perfil compartido (`/profile/{id}`) usa el diseno del resto de los perfiles, con barra de navegacion; sin nombre usa «Persona de Nexo Local».
- FR-007: Ningun dato nulo deja un hueco o un «?»: un avatar sin nombre dibuja una persona y un prestador sin nombre se muestra como «Prestador de Nexo Local»; sin identificador no hay toque que lleve a una ruta invalida.
- FR-008: Una direccion sin pantalla muestra «No encontramos esa pagina» con la forma de volver, sin texto tecnico; las rutas sin identificador (`/provider`, `/profile`, `/orders`, `/chat`, `/requests`) llevan a Inicio.
- FR-009: El boton Volver de las subpantallas regresa a Inicio cuando se llego desde un enlace y no hay pantalla anterior.

| Requisito | Comportamiento | Tarea | Criterio |
|---|---|---|---|
| FR-001 | Pedir la baja elimina la cuenta al instante: la app confirma «Tu cuenta se eliminó» sin plazo, sin opcion de conservarla y sin la leyenda de 30 dias. | T-001 | AC-001 |
| FR-002 | La hoja de confirmacion de la baja dice que es inmediata e irreversible, que los pedidos aceptados tambien se cancelan y que se conservan, sin datos personales, los pedidos terminados y las opiniones. | T-002 | AC-002 |
| FR-003 | Si la API responde que aun esta terminando de borrar, la app lo dice sin afirmar que ya no queda nada; la sesion se cierra igual. | T-003 | AC-003 |
| FR-004 | Las cuentas con baja pedida antes del cambio conservan la pantalla de recuperacion y sus 30 dias. | T-004 | AC-004 |
| FR-005 | La publicacion compartida (`/provider/{id}/work/{workId}`) carga a su prestador: muestra su nombre y foto, su nombre y su foto abren su perfil principal, y la pantalla lleva barra de navegacion. | T-005 | AC-005 |
| FR-006 | El perfil compartido (`/profile/{id}`) usa el diseno del resto de los perfiles, con barra de navegacion; sin nombre usa «Persona de Nexo Local». | T-006 | AC-006 |
| FR-007 | Ningun dato nulo deja un hueco o un «?»: un avatar sin nombre dibuja una persona y un prestador sin nombre se muestra como «Prestador de Nexo Local»; sin identificador no hay toque que lleve a una ruta invalida. | T-007 | AC-007 |
| FR-008 | Una direccion sin pantalla muestra «No encontramos esa pagina» con la forma de volver, sin texto tecnico; las rutas sin identificador (`/provider`, `/profile`, `/orders`, `/chat`, `/requests`) llevan a Inicio. | T-008 | AC-008 |
| FR-009 | El boton Volver de las subpantallas regresa a Inicio cuando se llego desde un enlace y no hay pantalla anterior. | T-009 | AC-009 |

## 5. Contratos y limites
`POST /v1/identity/me/deletion` responde `200` con `status: "deleted"` cuando ya borro todo, o `202` con `pendingDeletion` si falta terminar (ver la ficha de la API). `DELETE /v1/identity/me/deletion` solo aplica a bajas anteriores. La API entrega `GET /v1/discovery/providers/{id}/works` sin el prestador: la app lo pide con `GET /v1/discovery/providers/{id}`.

## 6. Criterios de aceptacion
AC-001: prueba de widget: tras confirmar con contrasena aparece «Tu cuenta se eliminó» sin «Conservar mi cuenta», «30 días» ni «cambiaste de opinión», y la sesion se cierra.
AC-002: prueba de widget: la hoja dice «No hay plazo para arrepentirte» y «Esto no se puede deshacer» y no menciona 30 dias.
AC-003: prueba de widget: con respuesta `pendingDeletion` se lee «Estamos terminando de borrar tu información» y la app no se cierra.
AC-004: prueba de widget existente: con baja pendiente solo se puede conservar la cuenta o salir.
AC-005: prueba de widget: la publicacion compartida sin el bloque `provider` muestra el nombre del prestador, no «?», y tocar el nombre abre su perfil (`Información`).
AC-006: prueba de widget: perfil sin nombre muestra «Persona de Nexo Local», sin «?», con la barra inferior.
AC-007: pruebas: `ProviderMini.fromJson` sin nombre y avatar vacio.
AC-008: pruebas de widget: `/esta-pagina-no-existe` y `/provider`.
AC-009: prueba de widget: la publicacion no disponible ofrece «Ir al inicio» y vuelve a Inicio.

## 7. Dependencias
[061](../061-baja-historial-enlaces-chat/spec.md), [031](../031-perfil-prestador/spec.md).

## Aprobacion

Sin revisor humano identificado. Implementacion local no equivale a aprobacion.
