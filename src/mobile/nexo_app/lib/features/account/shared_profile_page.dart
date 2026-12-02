import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/env.dart';
import '../../app/theme/tokens.dart';
import '../../app/theme/typography.dart';
import '../../core/widgets/nexo_navigation.dart';
import '../../core/widgets/photo_feedback.dart';
import '../../core/widgets/ui.dart';
import '../../data/api_provider.dart';
import '../../data/models.dart';

final sharedProfileProvider = FutureProvider.autoDispose.family<Json, String>(
  (ref, id) => ref.watch(apiProvider).sharedProfile(id),
);

/// Nombre que se muestra cuando la API no trae uno: nunca queda un hueco ni un «?».
String sharedProfileName(Json profile) {
  final name = profile['name']?.toString().trim() ?? '';
  return name.isEmpty ? 'Persona de Nexo Local' : name;
}

/// Destino de los enlaces `/profile/{id}`: el perfil público de una persona que busca servicios, con el
/// mismo diseño que el resto de los perfiles y la barra de navegación para seguir explorando.
class SharedProfilePage extends ConsumerWidget {
  const SharedProfilePage({super.key, required this.id});
  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) => NexoPage(
    background: NexoColors.surface,
    bottom: const NexoNavigation(current: 0),
    child: Column(
      children: [
        const SubBar('Perfil'),
        Expanded(
          child: skeletonView(
            NexoSkeletonKind.providers,
            ref.watch(sharedProfileProvider(id)),
            (profile) {
              final name = sharedProfileName(profile);
              final photo = profile['photoUrl']?.toString();
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Container(
                    height: 120,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      gradient: const LinearGradient(colors: [Color(0xFFDCEDE7), Color(0xFFF8E9CF)]),
                    ),
                  ),
                  Transform.translate(
                    offset: const Offset(0, -40),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          customBorder: const CircleBorder(),
                          onTap: photo == null || photo.isEmpty
                              ? null
                              : () => showPhotoViewer(
                                  context,
                                  photo,
                                  title: 'Foto de perfil',
                                  circular: true,
                                  name: name,
                                  profileLink: 'https://${Env.linkHost}/profile/$id',
                                ),
                          child: NexoAvatar(name: name, url: photo, size: 80, border: true),
                        ),
                        const SizedBox(height: 12),
                        Text(name, style: NexoText.display(23, weight: FontWeight.w800)),
                        Text('Solicitante de Nexo Local', style: NexoText.body(14, color: NexoColors.muted)),
                        const SizedBox(height: 18),
                        Text(
                          'Por privacidad, aquí solo se muestran el nombre y la foto de perfil.',
                          style: NexoText.body(13.5, color: NexoColors.muted),
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
            onRetry: () => ref.invalidate(sharedProfileProvider(id)),
          ),
        ),
      ],
    ),
  );
}
