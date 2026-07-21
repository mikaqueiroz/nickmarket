import 'package:flutter/material.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/nickmarket_theme_extension.dart';

class NickMarketApp extends StatelessWidget {
  const NickMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NickMarket',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      // Placeholder de Fase 0 só para validar os design tokens visualmente;
      // login e navegação real chegam na Fase 1.
      home: const _FoundationScreen(),
    );
  }
}

class _FoundationScreen extends StatelessWidget {
  const _FoundationScreen();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = theme.extension<NickMarketColors>()!;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Center(
                  child: Text('🧺', style: TextStyle(fontSize: 28)),
                ),
              ),
              const SizedBox(height: 16),
              Text.rich(
                TextSpan(
                  style: theme.textTheme.headlineSmall,
                  children: [
                    const TextSpan(text: 'Nick'),
                    TextSpan(text: 'Market', style: TextStyle(color: theme.colorScheme.primary)),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Fase 0 concluída — Firebase, tema e schema prontos.',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(color: tokens.palette.inkSoft),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
