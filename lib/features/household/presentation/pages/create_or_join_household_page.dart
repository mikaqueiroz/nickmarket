import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../../../category/presentation/providers/category_providers.dart';
import '../../../notifications/domain/entities/app_notification.dart';
import '../../../notifications/presentation/providers/notification_providers.dart';
import '../providers/household_providers.dart';

/// Tela mostrada para um usuário autenticado que ainda não pertence a
/// nenhum household — só depois disso o app tem um `householdId` para
/// escopar todo o resto (listas, produtos, histórico de preços).
class CreateOrJoinHouseholdPage extends ConsumerStatefulWidget {
  const CreateOrJoinHouseholdPage({super.key});

  @override
  ConsumerState<CreateOrJoinHouseholdPage> createState() => _CreateOrJoinHouseholdPageState();
}

class _CreateOrJoinHouseholdPageState extends ConsumerState<CreateOrJoinHouseholdPage> {
  final _nameController = TextEditingController();
  final _codeController = TextEditingController();
  bool _isJoining = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final user = ref.read(authStateProvider).value;
    if (user == null) return;

    setState(() => _isLoading = true);
    final repo = ref.read(householdRepositoryProvider);
    final result = _isJoining
        ? await repo.joinViaInviteCode(
            _codeController.text,
            uid: user.uid,
            displayName: user.displayName ?? user.email ?? 'Sem nome',
            photoUrl: user.photoUrl,
          )
        : await repo.createHousehold(
            name: _nameController.text.trim(),
            ownerUid: user.uid,
            ownerDisplayName: user.displayName ?? user.email ?? 'Sem nome',
            ownerPhotoUrl: user.photoUrl,
          );

    if (!_isJoining) {
      await result.when(
        ok: (household) => ref.read(categoryRepositoryProvider).seedDefaultsIfEmpty(household.id),
        err: (_) async {},
      );
    } else {
      await result.when(
        ok: (household) {
          final displayName = user.displayName ?? user.email ?? 'Alguém';
          final existingMembers = household.memberIds.where((id) => id != user.uid).toList();
          if (existingMembers.isEmpty) return Future.value();
          return ref
              .read(notificationRepositoryProvider)
              .notifyUsers(
                existingMembers,
                householdId: household.id,
                type: NotificationType.memberJoined,
                title: 'Novo membro',
                body: '$displayName entrou em ${household.name}',
              );
        },
        err: (_) async {},
      );
    }

    if (!mounted) return;
    setState(() => _isLoading = false);
    result.when(
      ok: (household) => ref.read(activeHouseholdIdProvider.notifier).state = household.id,
      err: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Sua casa no NickMarket')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: false, label: Text('Criar')),
                ButtonSegment(value: true, label: Text('Entrar com código')),
              ],
              selected: {_isJoining},
              onSelectionChanged: (s) => setState(() => _isJoining = s.first),
            ),
            const SizedBox(height: 20),
            if (_isJoining) ...[
              Text('Peça o código de convite para quem já está no household.', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _codeController,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(labelText: 'Código de convite'),
              ),
            ] else ...[
              Text('Dê um nome para a casa (ex.: "Casa Almeida").', style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nome da casa'),
              ),
            ],
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : Text(_isJoining ? 'Entrar' : 'Criar casa'),
            ),
          ],
        ),
      ),
    );
  }
}
