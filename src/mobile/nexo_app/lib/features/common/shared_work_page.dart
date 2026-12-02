import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/widgets/nexo_button.dart';
import '../../core/widgets/nexo_navigation.dart';
import '../../core/widgets/ui.dart';
import '../../data/api_provider.dart';
import '../../data/models.dart';
import 'cards.dart';

/// La publicación compartida con su prestador. La API entrega los trabajos sin los datos de quien los
/// publicó; sin ellos el encabezado quedaba vacío («?») y tocarlo abría una ruta sin identificador.
final sharedWorkProvider = FutureProvider.autoDispose.family<Work, (String, String)>((ref, ids) async {
  final api = ref.read(apiProvider);
  final results = await Future.wait<Object>([api.providerWorks(ids.$1), api.provider(ids.$1)]);
  final works = results[0] as List<Work>;
  final profile = results[1] as ProviderProfile;
  final found = works.where((work) => work.id == ids.$2).firstOrNull;
  if (found == null) throw StateError('La publicación no está disponible o fue eliminada.');
  return found.copyWith(provider: profile.mini);
});

/// Destino de los enlaces `/provider/{id}/work/{workId}`: la publicación completa, con el perfil de su
/// autor a un toque y la barra de navegación para seguir explorando.
class SharedWorkPage extends ConsumerWidget {
  const SharedWorkPage({super.key, required this.providerId, required this.workId});
  final String providerId;
  final String workId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final value = ref.watch(sharedWorkProvider((providerId, workId)));
    return NexoPage(
      background: NexoColors.surface,
      bottom: const NexoNavigation(current: 0),
      child: Column(
        children: [
          const SubBar('Publicación'),
          Expanded(
            child: value.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => _Unavailable(
                title: 'Esta publicación ya no está disponible',
                text: 'Puede que su autor la haya quitado o que el enlace esté incompleto.',
                onRetry: () => ref.invalidate(sharedWorkProvider((providerId, workId))),
              ),
              data: (work) => SingleChildScrollView(child: WorkCard(work: work)),
            ),
          ),
        ],
      ),
    );
  }
}

/// Estado vacío de un enlace compartido: explica qué pasó y deja salir sin errores técnicos.
class _Unavailable extends StatelessWidget {
  const _Unavailable({required this.title, required this.text, required this.onRetry});
  final String title;
  final String text;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: NexoText.display(18, weight: FontWeight.w700),
          ),
          const SizedBox(height: 8),
          Text(
            text,
            textAlign: TextAlign.center,
            style: NexoText.body(14, color: NexoColors.muted),
          ),
          const SizedBox(height: 20),
          NexoButton(label: 'Reintentar', block: false, onPressed: onRetry),
          const SizedBox(height: 8),
          NexoButton(
            label: 'Ir al inicio',
            block: false,
            variant: NexoButtonVariant.ghost,
            onPressed: () => context.go(Routes.home),
          ),
        ],
      ),
    ),
  );
}
