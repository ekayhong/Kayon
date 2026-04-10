import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/login/presentation/providers/auth_notifier.dart';

class AuthGuardWidget extends ConsumerWidget {
  final Widget child;
  final String redirectTo;

  const AuthGuardWidget({
    super.key,
    required this.child,
    this.redirectTo = '/login',
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAuthenticated = ref.read(authNotifierProvider.notifier).currentUser != null;
    
    if (isAuthenticated) {
      return child;
    }
    
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) {
        Navigator.of(context).pushReplacementNamed(redirectTo);
      }
    });
    return const Scaffold(body: Center(child: CircularProgressIndicator()));
  }
}
