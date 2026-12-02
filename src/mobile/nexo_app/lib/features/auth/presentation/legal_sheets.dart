import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/env.dart';

import '../../../app/theme/tokens.dart';
import '../../../app/theme/typography.dart';
import '../../../core/widgets/nexo_button.dart';
import '../../../core/widgets/nexo_sheet.dart';
import '../../../core/widgets/toast.dart';

/// Aviso simplificado (identidad y domicilio, datos, fines, cómo limitar su uso y dónde está
/// el integral). El texto completo y vigente vive en la landing: al cambiar uno, revisar el otro.
/// Páginas legales de la landing (requisito 16/17): aviso de privacidad,
/// términos y cómo eliminar la cuenta. La landing debe publicarlas en estas
/// rutas; se abren en el navegador.
class LegalPages {
  LegalPages._();
  static const privacy = 'privacidad';
  static const terms = 'terminos';
  static const deleteAccount = 'eliminar-cuenta';
}

/// Abre una página de la landing. Devuelve false si no está configurada.
Future<bool> openLanding(String page) async {
  final url = Env.landingPage(page);
  if (url == null) return false;
  final ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  if (!ok) showNexoToast('No se pudo abrir la página.');
  return ok;
}

Future<void> showPrivacySheet(
  BuildContext context,
) => _legal(context, 'Aviso de privacidad', page: LegalPages.privacy, [
  (
    'Quién es responsable',
    'Kevin Daniel Martínez Granados, responsable de Nexo Local, con domicilio en Callejón Colonial No. 10, Santa María Magdalena, C.P. 42860, Tepeji del Río, Hidalgo. Contacto: contacto@nexolocalapp.com.mx.',
  ),
  (
    'Qué datos usamos',
    'Tu correo, tu nombre, tu ubicación, lo que publicas, tus pedidos, mensajes, fotos y notas de voz, y datos técnicos del teléfono. El teléfono y la foto de perfil son opcionales. Si ofreces servicios, también los datos de tu perfil. No pedimos datos sensibles.',
  ),
  (
    'Para qué los usamos',
    'Para conectarte con prestadores o con personas que buscan un servicio, mostrar resultados cercanos, mantener la seguridad de la comunidad y moderar contenido.',
  ),
  (
    'Tu ubicación',
    'Usamos el punto que marcas para calcular distancias. Si atiendes en un local (solo en local, o en local y a domicilio), la ubicación exacta de tu local se muestra a otras personas para que puedan llegar. Si atiendes solo a domicilio, se ve una zona aproximada.',
  ),
  (
    'Tu correo y tu número',
    'No se muestran en tu perfil. Tu número solo lo ve la otra persona si tú lo compartes para una llamada.',
  ),
  (
    'Avisos y datos en tu teléfono',
    'Si activas los avisos guardamos un identificador de tu teléfono para enviarlos; se quita al desactivarlos o al cerrar sesión. Lo último que viste se guarda en tu teléfono para mostrarlo sin señal y se borra al cerrar sesión.',
  ),
  (
    'Inteligencia artificial y fotos',
    'La sugerencia de categoría por foto se calcula en tu teléfono. Si usas el asistente de redacción, enviamos tu texto a un servicio de inteligencia artificial después de quitar los teléfonos, correos, enlaces y domicilios que se detecten; no publica nada por ti. Si el buscador no reconoce lo que escribes, puede enviar ese texto al servicio para saber qué oficio buscas: no escribas datos personales al buscar.',
  ),
  (
    'Lo que no hacemos',
    'No cobramos comisiones, no vendemos tus datos y no compartimos tu información con terceros con fines de publicidad.',
  ),
  (
    'Tus derechos y cómo limitar el uso',
    'Puedes pedir acceso, rectificación, cancelación u oposición, revocar tu consentimiento o limitar el uso de tus datos escribiendo a contacto@nexolocalapp.com.mx. También puedes quitar permisos en tu teléfono o eliminar tu cuenta en Cuenta, «Privacidad y cuenta».',
  ),
  (
    'Conservación',
    'Al confirmar la eliminación se borran al instante tu perfil, publicaciones, solicitudes, mensajes y datos de contacto; no hay plazo para arrepentirte. Los pedidos completados y las opiniones se conservan sin tus datos.',
  ),
]);

Future<void> showTermsSheet(BuildContext context) => _legal(context, 'Términos de uso', page: LegalPages.terms, [
  (
    'Qué es Nexo Local',
    'Una red que conecta a personas que buscan un servicio con quienes lo ofrecen. No intervenimos en el trato, el precio ni el pago.',
  ),
  (
    'Tu responsabilidad',
    'La información de tu perfil o de tus publicaciones debe ser verdadera. El trato se cierra entre ambas partes.',
  ),
  (
    'Contenido',
    'No se permite contenido ofensivo, engañoso o que muestre datos de terceros. Las publicaciones pueden ser reportadas y revisadas por moderación.',
  ),
  (
    'Cuentas',
    'Puedes cerrar sesión o eliminar tu cuenta en cualquier momento. Podemos suspender cuentas que incumplan estas reglas.',
  ),
]);

Future<void> _legal(BuildContext context, String title, List<(String, String)> parts, {String? page}) {
  final full = page == null ? null : Env.landingPage(page);
  return showNexoSheet<void>(
    context,
    builder: (ctx) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SheetHeader(
          title,
          subtitle: full == null
              ? 'Resumen. La versión completa se publica en nuestra página.'
              : 'Resumen. La versión completa y vigente está en nuestra página.',
        ),
        for (final (h, p) in parts) ...[
          const SizedBox(height: 10),
          Text(h, style: NexoText.display(14, letterSpacing: 0)),
          const SizedBox(height: 4),
          Text(p, style: NexoText.body(14, color: NexoColors.muted, height: 1.45)),
        ],
        const SizedBox(height: 16),
        if (full != null) ...[
          NexoButton(
            label: 'Ver versión completa',
            variant: NexoButtonVariant.line,
            onPressed: () => openLanding(page!),
          ),
          const SizedBox(height: 8),
        ],
        NexoButton(label: 'Entendido', onPressed: () => Navigator.of(ctx).pop()),
      ],
    ),
  );
}
