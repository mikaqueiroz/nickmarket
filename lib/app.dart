import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/providers/auth_providers.dart';
import 'features/household/presentation/pages/create_or_join_household_page.dart';
import 'features/household/presentation/pages/household_home_page.dart';
import 'features/household/presentation/providers/household_providers.dart';
import 'features/settings/presentation/providers/settings_providers.dart';

class NickMarketApp extends ConsumerWidget {
  const NickMarketApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uid = ref.watch(authStateProvider).value?.uid;
    final themeMode = uid == null ? ThemeMode.system : ref.watch(userSettingsProvider(uid)).value?.themeMode;

    return MaterialApp(
      title: 'NickMarket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode ?? ThemeMode.system,
      home: const _RootRouter(),
    );
  }
}

/// Decide qual tela mostrar com base em quem está logado e se já tem um
/// household ativo: Login → escolher/criar household → Home. Fase 2 constrói
/// o conteúdo real da Home; aqui é só o roteamento.
class _RootRouter extends ConsumerWidget {
  const _RootRouter();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authStateProvider);

    return authState.when(
      loading: () => const _LoadingScreen(),
      error: (_, _) => const LoginPage(),
      data: (user) {
        if (user == null) return const LoginPage();
        return _HouseholdGate(uid: user.uid);
      },
    );
  }
}

class _HouseholdGate extends ConsumerWidget {
  const _HouseholdGate({required this.uid});

  final String uid;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final householdsAsync = ref.watch(userHouseholdsProvider(uid));

    return householdsAsync.when(
      loading: () => const _LoadingScreen(),
      error: (_, _) => const CreateOrJoinHouseholdPage(),
      data: (households) {
        if (households.isEmpty) {
          return const CreateOrJoinHouseholdPage();
        }

        final activeId = ref.watch(activeHouseholdIdProvider);
        final active = activeId != null && households.any((h) => h.id == activeId)
            ? activeId
            : households.first.id;

        // Auto-seleciona (household único, ou o primeiro) sem exigir um passo
        // extra do usuário; trocar de household fica pra quando houver mais
        // de uma tela para justificar um seletor de verdade.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (ref.read(activeHouseholdIdProvider) != active) {
            ref.read(activeHouseholdIdProvider.notifier).state = active;
          }
        });

        return const HouseholdHomePage();
      },
    );
  }
}

class _LoadingScreen extends StatelessWidget {
  const _LoadingScreen();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
