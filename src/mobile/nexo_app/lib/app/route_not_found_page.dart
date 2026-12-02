import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/auth/session_controller.dart';
import '../core/widgets/nexo_button.dart';
import '../features/auth/presentation/done_view.dart';
import 'router.dart';

/// Lo que se ve cuando una dirección no lleva a ninguna pantalla (enlace incompleto o viejo). Reemplaza la
/// pantalla técnica de la biblioteca de rutas: explica qué pasó y deja volver sin dar un error crudo.
class RouteNotFoundPage extends ConsumerWidget {
  const RouteNotFoundPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final inside = ref.watch(sessionProvider.select((s) => s.isSignedIn || s.isGuest));
    return DoneView(
      icon: 'info',
      tone: DoneTone.warning,
      title: 'No encontramos esa página',
      message: 'Es posible que el enlace esté incompleto o que el contenido ya no exista.',
      footer: [
        NexoButton(
          label: inside ? 'Ir al inicio' : 'Volver',
          tall: true,
          onPressed: () => context.go(inside ? Routes.home : Routes.welcome),
        ),
      ],
    );
  }
}
