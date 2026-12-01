# 061 - Baja de cuenta, historial, contacto, enlaces propios y carga del chat

Fecha: 2026-11-30. Estado: implementacion local; aceptacion humana pendiente.
Constitucion: [rectora](../../constitution.md).

Estado: Borrador documental; implementacion local sin aprobacion humana.

## 1. Contexto

Pruebas en telefono de la persona usuaria: la app se cerraba al terminar la baja, la pantalla de baja pendiente era pobre, el historial mostraba `created`/`accepted`, el numero quedaba cargando, los enlaces usaban `nexolocal://` y las fotos y notas de voz tardaban al abrir el chat.

## 2. Objetivo

Corregir esos recorridos sobre el diseno existente y alinear los avisos con el aviso de privacidad publicado.

## 3. Alcance

Pantallas citadas, enlaces y rendimiento del chat. Fuera: iOS, cambios de contrato HTTP y vista web del contenido compartido.

## 4. Requisitos
- FR-001: Pedir la baja no cierra la app: aunque otra peticion pierda la sesion antes de la respuesta, se muestra una confirmacion con la fecha y como arrepentirse.
- FR-002: Con baja pendiente se muestra una pantalla propia, sin barra inferior, con fecha limite, dias restantes y las opciones conservar o salir.
- FR-003: El historial del pedido se muestra en espanol, desde quien lo lee, con fecha y como linea de tiempo; un tipo desconocido no se muestra en ingles.
- FR-004: Si un numero no se puede ver se explica el motivo dentro de la hoja, sin quedar cargando.
- FR-005: Perfiles y publicaciones se comparten con https://nexolocalapp.com.mx; la app acepta esos enlaces solo para esas dos secciones y conserva los nexolocal:// anteriores.
- FR-006: Al elegir atencion en local se advierte antes de guardar que el punto exacto sera publico; el aviso resumido identifica al responsable y describe ubicacion, asistente y buscador con IA.
- FR-007: El historial cifrado se abre con una sola lectura de la boveda, la foto decodificada se conserva en memoria y las conversaciones recientes se preparan en segundo plano.
- NFR-001: En disco solo se guarda lo cifrado; al cambiar de cuenta se olvidan fotos y contenidos en memoria; sin dependencias nuevas.

| Requisito | Comportamiento | Tarea | Criterio |
|---|---|---|---|
| FR-001 | Pedir la baja no cierra la app: aunque otra peticion pierda la sesion antes de la respuesta, se muestra una confirmacion con la fecha y como arrepentirse | T-001 | AC-001 |
| FR-002 | Con baja pendiente se muestra una pantalla propia, sin barra inferior, con fecha limite, dias restantes y las opciones conservar o salir | T-002 | AC-002 |
| FR-003 | El historial del pedido se muestra en espanol, desde quien lo lee, con fecha y como linea de tiempo; un tipo desconocido no se muestra en ingles | T-003 | AC-003 |
| FR-004 | Si un numero no se puede ver se explica el motivo dentro de la hoja, sin quedar cargando | T-004 | AC-004 |
| FR-005 | Perfiles y publicaciones se comparten con https://nexolocalapp.com.mx; la app acepta esos enlaces solo para esas dos secciones y conserva los nexolocal:// anteriores | T-005 | AC-005 |
| FR-006 | Al elegir atencion en local se advierte antes de guardar que el punto exacto sera publico; el aviso resumido identifica al responsable y describe ubicacion, asistente y buscador con IA | T-006 | AC-006 |
| FR-007 | El historial cifrado se abre con una sola lectura de la boveda, la foto decodificada se conserva en memoria y las conversaciones recientes se preparan en segundo plano | T-007 | AC-007 |
| NFR-001 | En disco solo se guarda lo cifrado; al cambiar de cuenta se olvidan fotos y contenidos en memoria; sin dependencias nuevas | T-007 | AC-007 |

## 5. Contratos y limites
Sin cambios de contrato: `POST/DELETE /v1/identity/me/deletion`, `POST /v1/engagement/contacts/phone` y `GET /v1/engagement/orders/{id}` (timeline con `type`, `actor`, `at`). La API registra la version de terminos 2026-11-30. La web sirve `/provider/*` y `/profile/*` con una pagina que abre la app. La apertura directa sin preguntar requiere publicar `assetlinks.json` con la huella real de firma, pendiente.

## 6. Criterios de aceptacion
AC-001: prueba de widget: la sesion se cierra durante la peticion, la app sigue abierta y confirma.
AC-002: prueba de widget: pantalla de recuperacion sin navegacion; Conservar llega a DELETE /v1/identity/me/deletion.
AC-003: prueba de widget y de formato de fecha: ningun texto created/accepted ni tipo desconocido.
AC-004: prueba de widget con contact.phone_not_available: aviso visible, sin indicador de carga.
AC-005: pruebas de seguridad: hosts, puertos, rutas privadas y recorridos con '..' rechazados.
AC-006: revision de textos en onboarding, editor de zona, selector de mapa y hoja de privacidad.
AC-007: prueba: 40 mensajes en una transaccion y cero en la recarga; sobre alterado o de otra conversacion no reutiliza contenido.

## 7. Dependencias
[031](../031-perfil-prestador/spec.md), [049](../049-ia-generativa-y-ml/spec.md).

## Aprobacion

Sin revisor humano identificado. Implementacion local no equivale a aprobacion.
