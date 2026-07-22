import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/error/result.dart';
import '../providers/auth_providers.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();

  bool _isSignUp = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _run(Future<Result<Object?>> Function() action) async {
    setState(() => _isLoading = true);
    final result = await action();
    if (!mounted) return;
    setState(() => _isLoading = false);
    result.when(
      ok: (_) {},
      err: (failure) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(failure.message)));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final repo = ref.read(authRepositoryProvider);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Center(
            child: SingleChildScrollView(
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
                    child: const Center(child: Text('🧺', style: TextStyle(fontSize: 28))),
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
                    'Sua lista de compras, e a memória\nde preços do seu mercado.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 34),
                  OutlinedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _run(() => repo.signInWithGoogle()),
                    child: const Text('🔵 Continuar com Google'),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: Divider(color: theme.colorScheme.outline)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text('ou entre com e-mail', style: theme.textTheme.bodySmall),
                      ),
                      Expanded(child: Divider(color: theme.colorScheme.outline)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (_isSignUp) ...[
                    TextField(
                      controller: _nameController,
                      decoration: const InputDecoration(labelText: 'Nome'),
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'E-mail'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Senha'),
                  ),
                  const SizedBox(height: 18),
                  ElevatedButton(
                    onPressed: _isLoading
                        ? null
                        : () => _run(() {
                            final email = _emailController.text.trim();
                            final password = _passwordController.text;
                            return _isSignUp
                                ? repo.signUpWithEmail(
                                    email: email,
                                    password: password,
                                    displayName: _nameController.text.trim(),
                                  )
                                : repo.signInWithEmail(email: email, password: password);
                          }),
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : Text(_isSignUp ? 'Criar conta' : 'Entrar'),
                  ),
                  const SizedBox(height: 14),
                  TextButton(
                    onPressed: _isLoading ? null : () => setState(() => _isSignUp = !_isSignUp),
                    child: Text(
                      _isSignUp ? 'Já tem conta? Entrar' : 'Não tem conta? Criar conta',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
