import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/session_provider.dart';
import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/page_route_3d.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with SingleTickerProviderStateMixin {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();
  final _authService = AuthService();
  bool _loading = false;

  late final AnimationController _float = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 8),
  )..repeat();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    _float.dispose();
    super.dispose();
  }

  Future<void> _onLogin() async {
    setState(() => _loading = true);
    final user = await _authService.login(
      _loginController.text,
      _passwordController.text,
    );
    if (!mounted) return;
    setState(() => _loading = false);

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login ou mot de passe incorrect')),
      );
      return;
    }

    context.read<SessionProvider>().signIn(user);
    Navigator.of(context)
        .pushReplacement(PageRoute3D(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final form = _FloatingCard(
      float: _float,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.checkroom, size: 48, color: AppTheme.ink),
          const SizedBox(height: 32),
          TextField(
            controller: _loginController,
            keyboardType: TextInputType.text,
            autofillHints: const [AutofillHints.username],
            decoration: const InputDecoration(
              labelText: 'Login',
              prefixIcon: Icon(Icons.person_outline),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _passwordController,
            obscureText: true,
            decoration: const InputDecoration(
              labelText: 'Password',
              prefixIcon: Icon(Icons.lock_outline),
            ),
            onSubmitted: (_) => _onLogin(),
          ),
          const SizedBox(height: 36),
          FilledButton(
            onPressed: _loading ? null : _onLogin,
            child: _loading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text('Se connecter'),
          ),
        ],
      ),
    );

    return Scaffold(
      appBar: AppBar(title: const Text(AppTheme.appName)),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 700),
              curve: Curves.easeOutCubic,
              child: form,
              builder: (context, t, child) => Opacity(
                opacity: t,
                child: Transform.translate(
                  offset: Offset(0, 30 * (1 - t)),
                  child: child,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FloatingCard extends StatelessWidget {
  final Animation<double> float;
  final Widget child;

  const _FloatingCard({required this.float, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: float,
      child: Container(
        padding: const EdgeInsets.fromLTRB(32, 40, 32, 32),
        decoration: BoxDecoration(
          color: AppTheme.surface,
          border: Border.all(color: AppTheme.hairline),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 40,
              offset: const Offset(0, 20),
            ),
          ],
        ),
        child: child,
      ),
      builder: (context, child) {
        final a = float.value * 2 * math.pi;
        const maxAngle = 0.06;
        return Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, 0.001)
            ..rotateX(maxAngle * math.sin(a))
            ..rotateY(maxAngle * math.cos(a)),
          child: child,
        );
      },
    );
  }
}
