# Auditoría de evaluación v1 — Móvil

Fuente de las preguntas: **Prompts para evaluar v1** (16/nov/2026). Auditoría del 2026-12-01 sobre `develop`
(API `256cd18`, app `a8ed647`). Cada dato se obtuvo ejecutando o leyendo el código; lo que no se pudo
comprobar dice **No verificado**. Redactada con asistencia de Claude Code; revisión humana pendiente.

## Resultados

| # | Pregunta | Respuesta |
|---|---|---|
| 1 | Nivel de seguridad DevSecOps | **9.5 de 16 controles (59 %)**. Rúbrica propia (anexo A). |
| 2 | ¿Vulnerabilidades críticas? | **Las herramientas no encontraron ninguna:** OSV 193 paquetes sin hallazgos; Semgrep solo 2 de configuración de Dependabot (corregidos). gitleaks marcó 3 cadenas en pruebas: son UUID usados como claves de idempotencia (**falsos positivos**). Carencias: sin *certificate pinning*, sin detección de root o integridad, sin DAST móvil. Hallazgo de privacidad: **un segundo aviso, antiguo, publicado en GitHub Pages** (corregido con redirecciones; surte efecto al integrar en `develop`). |
| 3 | Herramientas en CI | gitleaks, OSV-Scanner, revisión de dependencias del PR, `dart format`, `flutter analyze`, revisión de AndroidManifest y *build*, actionlint y permisos, un trabajo por archivo de prueba, cobertura combinada, matriz SemVer, APK de prueba. **Solo `SDD / docs` y `Git / flow` son obligatorios para integrar.** |
| 4 | Herramientas en CD | AAB firmado con llave desde secretos (se borra del *runner*), `--obfuscate --split-debug-info`, símbolos guardados, publicación a Google Play por pistas (interna desde `release/*`, producción desde `main`) con entornos de GitHub. La protección de esos entornos: **no verificada**. |
| 5 | Endpoints que usa la app | **90 de las 94** operaciones, más el hub del chat. No usa: `DELETE /v1/discovery/uploads/{id}`, `DELETE /v1/engagement/chat-keys/devices/{id}`, `DELETE /v1/identity/me/profile-share` ni la ruta interna de elegibilidad. |
| 6 | Agentes de IA | **2 declarados:** Codex y Claude Code. |
| 7 | Skills | **0 versionados.** La v2 declara 5 a nivel de usuario; **no verificable**. |
| 8 | ¿Memoria.md? | **Sí.** |
| 9 | Pruebas unitarias | **182 aprobadas** (17 archivos). |
| 10 | Pruebas de seguridad | **69 aprobadas** antes; **70** con la de logout (9 archivos). |
| 11 | Pruebas de integración | **114 aprobadas** antes; **118** con las añadidas (14 archivos). Usan un servidor simulado. |
| 12 | Pantallas con consumo sin pruebas | 36 archivos de pantalla o flujo consumen endpoints. Antes, **8 llamadas no se ejecutaban en ninguna suite** (iniciar sesión, logout, 3 de registro y recuperación, restablecer contraseña, editar y reintentar mensaje): **corregido**. Pantallas que cada suite no ejecuta: unitaria 4, integración 14, seguridad 13. Detalle por pantalla en el anexo B. |
| 13 | Otras pruebas | Pruebas de *widgets* y diseño (accesibilidad básica y movimiento reducido), cifrado Signal nativo, verificación del pipeline. Existe `integration_test` para teléfono físico (5 recorridos), **no ejecutado** en esta auditoría. Cobertura de la capa lógica 81.5 % (mínimo 45 %). |
| 14 | Protocolos MCP | **Ninguno en la app ni en el repositorio.** En el desarrollo con Claude Code se usaron conectores MCP externos. |
| 15 | ¿Se validan imágenes inapropiadas? | **Sí**, en la API con Azure AI Content Safety antes de aprobar la subida; la app limita formato y tamaño. **Excepción:** el chat cifrado de extremo a extremo no se modera. |
| 16 | ¿Se valida texto inapropiado? | **Sí** en perfil, publicaciones, solicitudes, interés, pedidos, opiniones, mensajes no cifrados, nombre de cuenta y asistente (Content Safety; el repositorio incluye una lista de groserías para cargar en el servicio). Los reportes se marcan sin rechazarse. **No** en el chat cifrado. Que el servicio y la lista estén configurados en producción: **no verificado**. |
| 17 | ¿Módulo para eliminar la cuenta? | **Sí:** con contraseña, 30 días para cancelar, confirmación y pantalla de recuperación (NEX-84), y página web. Para bajas pedidas por correo **no se encontró herramienta** de ejecución. |
| 18 | Permisos | Declarados por la app: `INTERNET`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, `POST_NOTIFICATIONS`, `RECORD_AUDIO`. Añadidos por bibliotecas (leídos del APK de depuración): `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `VIBRATE`, `com.google.android.c2dm.permission.RECEIVE` y un permiso interno de receptores. |
| 19 | ¿Se mantiene viva al cerrarla? | **No** hay servicio en primer plano. Al cerrarla, FCM puede despertar un manejador en segundo plano para los avisos. La **sesión se conserva** en almacenamiento seguro. |
| 20 | Machine learning | En el teléfono: **ML Kit Image Labeling** sugiere la categoría por foto. En el servidor: **ML.NET** deduce la categoría de la búsqueda. |
| 21 | IA generativa | **Asistente de redacción** (`POST /v1/assist/draft`, Azure OpenAI) y, en el servidor, respaldo con IA para el buscador. La configuración en producción: **no verificada**. |
| 22 | ¿Logout consumiendo endpoint? | **Sí**, `POST /v1/identity/logout`; después borra los datos locales. Si el servidor no responde, cierra en el teléfono y lo avisa. **Antes no tenía ninguna prueba; ahora sí.** |

## Parches de esta auditoría (NEX-85; integrados en develop)

- Pruebas de las 8 llamadas que ninguna suite ejecutaba, incluido el logout (370 pruebas aprobadas; cobertura lógica 81.5 %).
- Las páginas legales antiguas de GitHub Pages redirigen al aviso vigente; la guía de publicación usa el dominio propio.
- Espera de 7 días en Dependabot.

## Pendiente (requiere decisión, costo o acceso)

- Marcar como **obligatorios** en GitHub el pipeline (`5 · Puerta de calidad` en la API y el trabajo de CI verde en la app) y exigir al menos 1 aprobación.
- Desplegar la API; después comprobar cabeceras, que los límites distingan direcciones y que Application Insights reciba datos (revisar costo y que no lleguen datos personales).
- Revisar en el portal de Azure la causa de los 502 observados (2 instancias B1 ya confirmadas con captura del portal el 2026-12-01).
- Poner `LANDING_URL=https://nexolocalapp.com.mx` en las variables del repositorio y las URL nuevas en Play Console.
- OIDC para desplegar la API; DAST sobre rutas reales; alertas; SBOM y firma de artefactos; WAF.
- Decidir *pinning* y Play Integrity, y el proveedor de CDN. El análisis estático móvil (mobsfscan) se prepara aparte.
- Pruebas funcionales y de aislamiento para las rutas del anexo B; recorrido en teléfono físico.

## Anexo A · Rúbrica DevSecOps (propia)

1 = cumple, 0.5 = parcial, 0 = no.

| Control | Valor |
|---|---|
| Secretos en CI | 1 |
| Dependencias vulnerables en CI | 1 |
| Análisis estático (solo `flutter analyze`, sin SAST de seguridad) | 0.5 |
| Pruebas de seguridad en CI | 1 |
| Revisión de manifiesto y *build* | 1 |
| Acciones fijadas y permisos mínimos | 1 |
| Controles obligatorios para integrar | 0.5 |
| Revisión humana obligatoria | 0 |
| Firma con llaves fuera del repositorio | 1 |
| Ofuscación | 1 |
| Entrega por etapas (protección no verificada) | 0.5 |
| Almacenamiento seguro y solo HTTPS | 1 |
| *Certificate pinning* | 0 |
| Integridad o root | 0 |
| DAST móvil | 0 |
| SBOM | 0 |
| **Total de 16** | **9.5** |

## Anexo B · Pantallas y flujos que consumen endpoints (con las pruebas añadidas)

Método: cobertura de cada suite por separado. Se indica si la suite ejecuta algo del archivo de la pantalla y cuántas
de sus llamadas ejecuta en la capa de datos. Que se ejecute no prueba que esa pantalla haga bien la llamada.
La tabla se calculó después de añadir las pruebas de acceso.

| Pantalla o flujo (`lib/features/`) | Llamadas | Unitaria | Integración | Seguridad |
|---|---|---|---|---|
| `account/account_page.dart` | 9 | ejecuta la pantalla; 5/9 llamadas | ejecuta la pantalla; 8/9 llamadas | ejecuta la pantalla; 6/9 llamadas |
| `account/deletion_pages.dart` | 3 | ejecuta la pantalla; 2/3 llamadas | ejecuta la pantalla; 2/3 llamadas | ejecuta la pantalla; 2/3 llamadas |
| `account/my_profile_page.dart` | 9 | ejecuta la pantalla; 4/9 llamadas | **no ejecuta** la pantalla; 9/9 llamadas | **no ejecuta** la pantalla; 5/9 llamadas |
| `account/phone_sheet.dart` | 2 | ejecuta la pantalla; 1/2 llamadas | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 1/2 llamadas |
| `account/saved_page.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 0/1 llamadas |
| `account/shared_profile_page.dart` | 1 | **no ejecuta** la pantalla; 0/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 0/1 llamadas |
| `auth/presentation/code_page.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 0/1 llamadas |
| `auth/presentation/forgot_page.dart` | 1 | **no ejecuta** la pantalla; 0/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 0/1 llamadas |
| `auth/presentation/login_page.dart` | 1 | **no ejecuta** la pantalla; 0/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 0/1 llamadas |
| `auth/presentation/new_password_page.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 0/1 llamadas |
| `auth/presentation/register_account_page.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 0/1 llamadas |
| `auth/presentation/register_email_page.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 0/1 llamadas |
| `common/actions.dart` | 14 | ejecuta la pantalla; 8/14 llamadas | ejecuta la pantalla; 14/14 llamadas | ejecuta la pantalla; 8/14 llamadas |
| `common/cards.dart` | 3 | ejecuta la pantalla; 2/3 llamadas | ejecuta la pantalla; 3/3 llamadas | ejecuta la pantalla; 3/3 llamadas |
| `common/request_editor.dart` | 7 | ejecuta la pantalla; 2/7 llamadas | **no ejecuta** la pantalla; 7/7 llamadas | **no ejecuta** la pantalla; 4/7 llamadas |
| `common/shared_work_page.dart` | 1 | **no ejecuta** la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas |
| `common/work_editor.dart` | 7 | ejecuta la pantalla; 4/7 llamadas | **no ejecuta** la pantalla; 7/7 llamadas | **no ejecuta** la pantalla; 4/7 llamadas |
| `home/home_page.dart` | 5 | ejecuta la pantalla; 1/5 llamadas | ejecuta la pantalla; 5/5 llamadas | ejecuta la pantalla; 4/5 llamadas |
| `intelligence/assist_sheet.dart` | 1 | ejecuta la pantalla; 1/1 llamadas | **no ejecuta** la pantalla; 1/1 llamadas | ejecuta la pantalla; 1/1 llamadas |
| `location/location_picker_page.dart` | 2 | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 0/2 llamadas |
| `messages/chat_experience.dart` | 4 | ejecuta la pantalla; 1/4 llamadas | **no ejecuta** la pantalla; 4/4 llamadas | **no ejecuta** la pantalla; 2/4 llamadas |
| `messages/chat_page.dart` | 10 | ejecuta la pantalla; 1/10 llamadas | **no ejecuta** la pantalla; 10/10 llamadas | **no ejecuta** la pantalla; 3/10 llamadas |
| `messages/inbox_page.dart` | 4 | ejecuta la pantalla; 1/4 llamadas | ejecuta la pantalla; 4/4 llamadas | ejecuta la pantalla; 2/4 llamadas |
| `onboarding/provider_onboarding_page.dart` | 5 | ejecuta la pantalla; 3/5 llamadas | ejecuta la pantalla; 5/5 llamadas | ejecuta la pantalla; 4/5 llamadas |
| `orders/order_page.dart` | 9 | ejecuta la pantalla; 2/9 llamadas | ejecuta la pantalla; 9/9 llamadas | ejecuta la pantalla; 8/9 llamadas |
| `provider/compare_page.dart` | 1 | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 1/1 llamadas |
| `provider/edit_sheets.dart` | 10 | ejecuta la pantalla; 7/10 llamadas | **no ejecuta** la pantalla; 10/10 llamadas | **no ejecuta** la pantalla; 9/10 llamadas |
| `provider/provider_page.dart` | 8 | ejecuta la pantalla; 4/8 llamadas | **no ejecuta** la pantalla; 8/8 llamadas | **no ejecuta** la pantalla; 6/8 llamadas |
| `publish/publish_page.dart` | 10 | ejecuta la pantalla; 7/10 llamadas | ejecuta la pantalla; 10/10 llamadas | ejecuta la pantalla; 9/10 llamadas |
| `push/push_controller.dart` | 2 | ejecuta la pantalla; 0/2 llamadas | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 1/2 llamadas |
| `requests/interested_page.dart` | 2 | ejecuta la pantalla; 0/2 llamadas | **no ejecuta** la pantalla; 2/2 llamadas | **no ejecuta** la pantalla; 1/2 llamadas |
| `search/filters.dart` | 2 | ejecuta la pantalla; 1/2 llamadas | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 2/2 llamadas |
| `search/search_page.dart` | 5 | ejecuta la pantalla; 0/5 llamadas | ejecuta la pantalla; 5/5 llamadas | ejecuta la pantalla; 1/5 llamadas |
| `shell/guest_tour.dart` | 1 | ejecuta la pantalla; 0/1 llamadas | ejecuta la pantalla; 1/1 llamadas | ejecuta la pantalla; 1/1 llamadas |
| `shell/shell_page.dart` | 5 | ejecuta la pantalla; 3/5 llamadas | **no ejecuta** la pantalla; 5/5 llamadas | **no ejecuta** la pantalla; 3/5 llamadas |
| `shell/top_bar.dart` | 2 | ejecuta la pantalla; 1/2 llamadas | ejecuta la pantalla; 2/2 llamadas | ejecuta la pantalla; 0/2 llamadas |
