import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../core/auth/session_controller.dart';
import '../../core/auth/token_storage.dart';
import '../../core/network/api_client.dart';
import '../../core/widgets/nexo_button.dart';
import '../../core/widgets/toast.dart';
import '../../core/widgets/ui.dart';
import '../../data/api_provider.dart';
import '../auth/data/auth_repository.dart';
import '../auth/presentation/done_view.dart';
import '../auth/presentation/legal_sheets.dart';
import '../push/push_controller.dart';

/// Días de plazo de las bajas que se pidieron antes de que la baja fuera inmediata. Solo las usa la
/// pantalla de recuperación de esas cuentas.
const kDeletionGraceDays = 30;

/// Baja recién hecha: mientras exista, el router muestra la confirmación aunque la sesión ya se
/// haya cerrado. [completed] es falso si la API todavía está terminando de borrar.
class DeletionNotice {
  const DeletionNotice({this.completed = true});
  final bool completed;
}

class DeletionNoticeController extends Notifier<DeletionNotice?> {
  @override
  DeletionNotice? build() => null;

  void show({bool completed = true}) => state = DeletionNotice(completed: completed);
  void clear() => state = null;
}

final deletionNoticeProvider = NotifierProvider<DeletionNoticeController, DeletionNotice?>(
  DeletionNoticeController.new,
);

const _months = [
  'enero',
  'febrero',
  'marzo',
  'abril',
  'mayo',
  'junio',
  'julio',
  'agosto',
  'septiembre',
  'octubre',
  'noviembre',
  'diciembre',
];

String longDate(DateTime date) {
  final d = date.toLocal();
  return '${d.day} de ${_months[d.month - 1]} de ${d.year}';
}

/// Confirmación de que la cuenta se eliminó. La baja es inmediata y no se puede deshacer; la sesión
/// ya está cerrada.
class AccountDeletedPage extends ConsumerWidget {
  const AccountDeletedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notice = ref.watch(deletionNoticeProvider);
    void close() {
      ref.read(deletionNoticeProvider.notifier).clear();
      context.go(Routes.welcome);
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) close();
      },
      child: DoneView(
        title: 'Tu cuenta se eliminó',
        message: notice != null && !notice.completed
            ? 'Tu cuenta ya no se puede usar. Estamos terminando de borrar tu información y en unos minutos no quedará nada.'
            : 'Eliminamos tu perfil, tus publicaciones, tus solicitudes, tus mensajes y tus datos de contacto. No se puede deshacer.',
        extra: const [
          CheckList(
            items: [
              (true, 'Tu perfil y tus publicaciones ya no se ven.'),
              (true, 'Tus solicitudes y pedidos abiertos se cancelaron y se avisó a la otra persona.'),
              (
                false,
                'Para no alterar el historial de otras personas se conservan los pedidos terminados y las opiniones, sin tus datos.',
              ),
            ],
          ),
        ],
        footer: [
          NexoButton(label: 'Entendido', tall: true, onPressed: close),
          NexoButton(
            label: 'Qué se borra y qué se conserva',
            variant: NexoButtonVariant.ghost,
            onPressed: () => openLanding(LegalPages.deleteAccount),
          ),
        ],
      ),
    );
  }
}

/// Quien inicia sesión durante los 30 días decide aquí: conservar o salir.
class AccountRecoveryPage extends ConsumerStatefulWidget {
  const AccountRecoveryPage({super.key});

  @override
  ConsumerState<AccountRecoveryPage> createState() => _AccountRecoveryPageState();
}

class _AccountRecoveryPageState extends ConsumerState<AccountRecoveryPage> {
  bool _restoring = false;
  bool _leaving = false;

  Future<void> _restore() async {
    if (_restoring || _leaving) return;
    setState(() => _restoring = true);
    // Se toman antes de esperar: al cambiar la sesión esta pantalla desaparece.
    final api = ref.read(apiProvider);
    final storage = ref.read(tokenStorageProvider);
    final session = ref.read(sessionProvider.notifier);
    try {
      try {
        await api.cancelDeletion();
      } catch (e) {
        showNexoToast(apiErrorMessage(e));
        return;
      }
      final stored = await storage.read();
      final fresh = stored == null ? null : await refreshTokens(stored.refreshToken).catchError((Object _) => null);
      if (fresh == null) {
        // La cuenta ya quedó activa: basta con volver a entrar.
        await session.signOutLocal();
        showNexoToast('Tu cuenta sigue activa. Inicia sesión de nuevo.');
      } else {
        await session.updateTokens(fresh);
        showNexoToast('¡Listo! Tu cuenta sigue activa.');
      }
    } finally {
      if (mounted) setState(() => _restoring = false);
    }
  }

  Future<void> _leave() async {
    if (_restoring || _leaving) return;
    setState(() => _leaving = true);
    final session = ref.read(sessionProvider.notifier);
    final tokens = await ref.read(tokenStorageProvider).read();
    await ref.read(pushProvider.notifier).disable();
    if (tokens != null) await ref.read(authRepositoryProvider).logout(tokens.refreshToken);
    await session.signOutLocal();
  }

  @override
  Widget build(BuildContext context) {
    final requested = DateTime.tryParse(ref.watch(accountProvider).asData?.value?.deletionRequestedAt ?? '');
    final deadline = requested?.add(const Duration(days: kDeletionGraceDays));
    final left = deadline == null ? null : (deadline.difference(DateTime.now()).inHours / 24).ceil();
    return PopScope(
      canPop: false,
      child: DoneView(
        icon: 'clock',
        tone: DoneTone.warning,
        title: 'Tu cuenta está por eliminarse',
        message: deadline == null
            ? 'Todavía puedes conservarla.'
            : 'Se eliminará el ${longDate(deadline)}. '
                  '${left != null && left > 1 ? 'Te quedan $left días para conservarla.' : 'Es tu último día para conservarla.'}',
        extra: const [
          CheckList(
            items: [
              (true, 'Si la conservas, vuelven tu perfil, tus publicaciones y tus conversaciones.'),
              (false, 'Las solicitudes que se cerraron y los pedidos cancelados no se reactivan.'),
            ],
          ),
        ],
        footer: [
          NexoButton(label: 'Conservar mi cuenta', tall: true, loading: _restoring, onPressed: _restore),
          NexoButton(
            label: 'Seguir con la eliminación y salir',
            variant: NexoButtonVariant.line,
            loading: _leaving,
            onPressed: _leave,
          ),
        ],
      ),
    );
  }
}
