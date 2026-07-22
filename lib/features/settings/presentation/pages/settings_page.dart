import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../auth/presentation/providers/auth_providers.dart';
import '../providers/settings_providers.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key, required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settingsAsync = ref.watch(userSettingsProvider(uid));
    final repo = ref.read(settingsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: settingsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar ajustes: $error')),
        data: (settings) {
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Preferências', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Tema'),
                      trailing: SegmentedButton<ThemeMode>(
                        segments: const [
                          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Claro')),
                          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Auto')),
                          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Escuro')),
                        ],
                        selected: {settings.themeMode},
                        showSelectedIcon: false,
                        onSelectionChanged: (s) => repo.updateThemeMode(uid, s.first),
                      ),
                    ),
                    const Divider(height: 1),
                    SwitchListTile(
                      title: const Text('Notificações de preço'),
                      subtitle: const Text('Novo mínimo histórico e altas significativas'),
                      value: settings.priceAlertsEnabled,
                      onChanged: (v) => repo.updatePriceAlertsEnabled(uid, v),
                    ),
                    const Divider(height: 1),
                    const SwitchListTile(
                      title: Text('Sincronizar offline'),
                      subtitle: Text('Sempre ativo — o app funciona e guarda alterações sem internet'),
                      value: true,
                      onChanged: null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Text('Dados', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: [
                    ListTile(
                      title: const Text('Exportar CSV'),
                      trailing: TextButton(
                        onPressed: () => _showComingSoon(context),
                        child: const Text('exportar'),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      title: const Text('Exportar PDF'),
                      trailing: TextButton(
                        onPressed: () => _showComingSoon(context),
                        child: const Text('exportar'),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              OutlinedButton(
                onPressed: () => ref.read(authRepositoryProvider).signOut(),
                style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                child: const Text('Sair da conta'),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exportação chega numa fase futura — preparada na Fase 8.')),
    );
  }
}
