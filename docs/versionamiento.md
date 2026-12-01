# Matriz de versionamiento de la app

Requisito 11 del profesor: la matriz existe antes del desarrollo y se aplica en cada despliegue. El job **Versión · matriz y SemVer** del pipeline (`tools/ci/versionamiento.py`) falla si la versión de `pubspec.yaml` no aparece en esta tabla o si no coincide con la rama `release/x.y.z`.

## Reglas

| Parte | Formato | Cuándo cambia | Quién la pone |
|---|---|---|---|
| `MAYOR` | `X.0.0` | Cambia el contrato que la app consume y la versión anterior deja de funcionar con el backend | Equipo, en la rama release |
| `MENOR` | `0.Y.0` | Funcionalidad nueva (una o más specs) compatible con lo anterior | Equipo, al abrir `release/x.y.z` |
| `PARCHE` | `0.0.Z` | Solo correcciones en `release/*` o `hotfix/*` | Equipo |
| Build (`versionCode`) | `+N` | En cada AAB: `run_number` de GitHub + `BUILD_NUMBER_OFFSET` (1000). Nunca se repite ni baja | Pipeline |
| Etiqueta | `vX.Y.Z` | Al fusionar `release/x.y.z` en `main` | Equipo |

- `pubspec.yaml` lleva `version: X.Y.Z+N`; la `N` local es solo de referencia, Play recibe la del pipeline.
- La primera subida manual a Play (beta cerrada de 0.3.0) usa el `versionCode` **300** del pubspec. El desplazamiento del pipeline es 1000 justamente para que todo AAB posterior quede por encima de ese 300: Play rechaza cualquier `versionCode` que repita o baje respecto del ya subido.
- La app informa `APP_VERSION=X.Y.Z` al registrar el teléfono para push (`POST /v1/identity/devices`).
- Una versión ya subida a Play nunca se reutiliza: un rechazo o rollback publica un PARCHE nuevo.

## Matriz

| Versión | Build base | Rama | Specs incluidas | Backend que consume | Flutter / Dart | Pista Play | Estado |
|---|---|---|---|---|---|---|---|
| 0.1.0 | 100 | release/0.1.0 | 004, 017 (identidad y sesión) | `/v1/identity/*`, `/connect/token` | 3.29 / 3.7 | Ninguna | Histórica, sin publicar |
| 0.2.0 | 200 | release/0.2.0 | 026–048 (pantallas, resiliencia, pruebas, CI/CD, Play) | `/v1/identity`, `/v1/discovery`, `/v1/engagement`, `/v1/screens` | 3.29 / 3.7 | Ninguna | Histórica, sin publicar |
| 0.3.0 | 300 | release/0.3.0 | 049–052 (IA generativa y ML, push, SQLite y sincronización, privacidad y producción) | Lo anterior + `/v1/assist/draft`, `/v1/identity/devices` | 3.29 / 3.7 | Interna → producción | Preparada; pendiente de primera ejecución del pipeline |
| 0.3.1 | 301 | release/0.3.1 | 049-052 (sin cambio funcional) | Igual que 0.3.0 | 3.29 / 3.7 | Interna | Primera version publicada por el pipeline; minSdk 24 y simbolos nativos |
| 0.4.0 | 400 | release/0.4.0 | Consumo real de pedidos, opiniones, mensajes, guardados, contacto/reportes y notificaciones | API 0.4.0: `/v1/engagement` grupos 08-13 | 3.29 / 3.7 | Interna | Candidata; pendiente de API 0.4.0 en producción y prueba en dispositivo |
| 0.5.0 | 500 | release/0.5.0 | Buscador por intención (ML.NET + IA), ML de categoría por foto, asistente real, suite en dispositivo físico | API 0.4.1: lo anterior + `interpreted` en búsqueda, chat en vivo `/hubs/chat` | 3.38 / 3.10 | Interna → producción | Publicada en prueba cerrada (sin fuentes: se reemplaza por 0.5.1) |
| 0.5.1 | 502 | release/0.5.1 | Corrección: el asistente redacta con el servicio elegido; AAB con fuentes, iconos y avisos push (el 501 de Play salió sin el ícono de avisos) | Igual que 0.5.0 | 3.38 / 3.10 | Interna → producción | Publicada en prueba cerrada |
| 0.6.0 | 600 | release/0.6.0 | Enlaces del dominio propio (App Links) a perfiles y publicaciones, baja y recuperación de cuenta, historial de chat más rápido, aviso de ubicación pública | API 0.6.0: términos 2026-11-30 | 3.38 / 3.10 | Interna → producción | Candidata |

Al publicar, actualizar la columna Estado con la fecha y el enlace a la ejecución de GitHub Actions; no marcar como publicada sin esa evidencia.

## Compatibilidad con el backend

| App | Contrato mínimo del backend | Si falta el endpoint |
|---|---|---|
| 0.3.0 | Identidad (login, refresh, logout) en producción | El resto de grupos usa datos de ejemplo con aviso visible (spec 045); el asistente de IA informa que no está disponible y la persona escribe a mano (spec 049) |
| 0.3.1 | Identidad (login, refresh, logout) en producción | El resto de grupos usa datos de ejemplo con aviso visible (spec 045); el asistente de IA informa que no está disponible y la persona escribe a mano (spec 049) |
| 0.4.0 | API 0.4.0 en producción (grupos 01-14) | Pedidos, opiniones, mensajes, guardados, contacto y notificaciones muestran el error real (ya no usan datos de ejemplo); solo el asistente sigue con datos de ejemplo (spec 049) |
| 0.5.0 | API 0.4.1 en producción con asistente (`gpt-4.1-mini`) y buscador por intención | Chat en vivo, asistente real, categoría deducida del texto en la búsqueda y sugerencia de categoría por foto (ML Kit); suite de dispositivo físico |
| 0.5.1 | API 0.5.0 en producción | Igual que 0.5.0, con el asistente disponible sin texto previo |
