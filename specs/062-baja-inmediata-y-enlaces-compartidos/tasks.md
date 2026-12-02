# Tareas

- [ ] T-001 - FR-001/AC-001: Baja inmediata en la confirmacion y el contrato. Acepta: prueba de widget: tras confirmar con contrasena aparece «Tu cuenta se eliminó» sin «Conservar mi cuenta», «30 días» ni «cambiaste de opinión», y la sesion se cierra. Estado: implementada en local; aceptacion pendiente.
- [ ] T-002 - FR-002/AC-002: Hoja de confirmacion sin plazo. Acepta: prueba de widget: la hoja dice «No hay plazo para arrepentirte» y «Esto no se puede deshacer» y no menciona 30 dias. Estado: implementada en local; aceptacion pendiente.
- [ ] T-003 - FR-003/AC-003: Baja que el servidor aun termina. Acepta: prueba de widget: con respuesta `pendingDeletion` se lee «Estamos terminando de borrar tu información» y la app no se cierra. Estado: implementada en local; aceptacion pendiente.
- [ ] T-004 - FR-004/AC-004: Recuperacion solo para bajas anteriores. Acepta: prueba de widget existente: con baja pendiente solo se puede conservar la cuenta o salir. Estado: implementada en local; aceptacion pendiente.
- [ ] T-005 - FR-005/AC-005: Publicacion compartida con su prestador. Acepta: prueba de widget: la publicacion compartida sin el bloque `provider` muestra el nombre del prestador, no «?», y tocar el nombre abre su perfil (`Información`). Estado: implementada en local; aceptacion pendiente.
- [ ] T-006 - FR-006/AC-006: Perfil compartido con el diseno de los perfiles. Acepta: prueba de widget: perfil sin nombre muestra «Persona de Nexo Local», sin «?», con la barra inferior. Estado: implementada en local; aceptacion pendiente.
- [ ] T-007 - FR-007/AC-007: Datos nulos sin huecos ni «?». Acepta: pruebas: `ProviderMini.fromJson` sin nombre y avatar vacio. Estado: implementada en local; aceptacion pendiente.
- [ ] T-008 - FR-008/AC-008: Ruta no encontrada y rutas sin identificador. Acepta: pruebas de widget: `/esta-pagina-no-existe` y `/provider`. Estado: implementada en local; aceptacion pendiente.
- [ ] T-009 - FR-009/AC-009: Volver a Inicio desde un enlace. Acepta: prueba de widget: la publicacion no disponible ofrece «Ir al inicio» y vuelve a Inicio. Estado: implementada en local; aceptacion pendiente.

- [ ] Aceptacion humana en dispositivo y CI remoto.
