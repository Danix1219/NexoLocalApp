# Plan 061

1. Baja: rutas propias fuera de la barra inferior y aviso en memoria que sobrevive al cierre de sesion (FR-001, FR-002).
2. Historial y telefono: texto derivado de `type` y `actor`; aviso dentro de la hoja (FR-003, FR-004).
3. Enlaces: validar el texto original antes de interpretarlo como URI; `intent-filter` con `autoVerify` y script de preparacion Android (FR-005).
4. Avisos de ubicacion y aviso simplificado (FR-006).
5. Chat: lectura en bloque con las mismas comprobaciones, memoria por sesion, `ImageProvider` por adjunto y precarga desde la bandeja (FR-007, NFR-001). Limite: 6 conversaciones y 8 adjuntos en segundo plano.
