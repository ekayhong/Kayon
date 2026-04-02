import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:dio/dio.dart';
import '../../../../core/layout/app_shell.dart';
import '../../../../shared/widgets/altcha_widget.dart';
import '../../../../core/services/altcha_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/confirmation_login_message_storage.dart';
import '../../../settings/presentation/screens/policy_viewer_screen.dart';
import 'forgot_password_screen.dart';
import '../../../user/presentation/screens/register_screen.dart';
import '../providers/auth_notifier.dart';
import '../../data/models/auth_state.dart';

enum LoginMessageType { success, warning, error }

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({
    super.key,
    this.initialMessage,
    this.initialMessageType = LoginMessageType.success,
  });

  final String? initialMessage;
  final LoginMessageType initialMessageType;

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  String? _flashMessage;
  LoginMessageType _flashMessageType = LoginMessageType.success;
  String? _altchaPayload;
  int _altchaWidgetVersion = 0;
  late final AltchaService _altchaService;
  ProviderSubscription<AuthState>? _authSubscription;

  void _refreshAltchaChallenge() {
    if (!mounted) return;
    setState(() {
      _altchaPayload = null;
      _altchaWidgetVersion++;
    });
  }

  @override
  void initState() {
    super.initState();

    _flashMessage = widget.initialMessage?.trim().isNotEmpty == true
        ? widget.initialMessage!.trim()
        : null;
    _flashMessageType = widget.initialMessageType;

    _restoreFlashMessageIfNeeded();

    // Configurer Dio avec timeouts appropriés
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );

    _altchaService = AltchaService(dio: dio, baseUrl: ApiConstants.baseUrl);

    _authSubscription = ref.listenManual<AuthState>(authNotifierProvider, (
      previous,
      next,
    ) {
      if (!mounted) return;

      next.maybeWhen(
        authenticated: (_) {
          // Évite d'afficher un ancien snackbar d'erreur après succès.
          ScaffoldMessenger.of(context).clearSnackBars();

          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const AppShell()),
            );
          });
        },
        error: (message) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) return;

            // Ignore les callbacks périmés si l'état n'est plus en erreur.
            final stillError = ref
                .read(authNotifierProvider)
                .maybeWhen(error: (_) => true, orElse: () => false);
            if (!stillError) return;

            final lowerMessage = message.toLowerCase();
            final isAltchaFailure =
                lowerMessage.contains('altcha') ||
                lowerMessage.contains('challenge') ||
                lowerMessage.contains('sécurité');

            if (isAltchaFailure) {
              _refreshAltchaChallenge();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: const Text(
                    'Le challenge de sécurité a expiré ou est invalide. Un nouveau challenge a été généré.',
                  ),
                  backgroundColor: Colors.orange,
                  action: SnackBarAction(
                    label: 'Réessayer',
                    onPressed: _refreshAltchaChallenge,
                  ),
                ),
              );
              return;
            }

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(message)));
          });
        },
        orElse: () {},
      );
    });
  }

  Future<void> _restoreFlashMessageIfNeeded() async {
    if (_flashMessage != null) {
      await clearConfirmationLoginMessage();
      return;
    }

    final storedMessage = await readConfirmationLoginMessage();
    if (!mounted || storedMessage == null) return;

    final type = switch (storedMessage.type) {
      'warning' => LoginMessageType.warning,
      'error' => LoginMessageType.error,
      _ => LoginMessageType.success,
    };

    setState(() {
      _flashMessage = storedMessage.message;
      _flashMessageType = type;
    });

    await clearConfirmationLoginMessage();
  }

  @override
  void dispose() {
    _authSubscription?.close();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    // Vérifier que le challenge ALTCHA est résolu
    if (_altchaPayload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez attendre la validation de sécurité'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    await ref
        .read(authNotifierProvider.notifier)
        .login(
          _emailController.text.trim(),
          _passwordController.text,
          altchaPayload: _altchaPayload,
        );
  }

  Future<void> _openPolicy(String slug, String title) async {
    if (context.mounted) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PolicyViewerScreen(policySlug: slug, title: title),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authNotifierProvider);
    final initialMessage = _flashMessage?.trim();

    final isLoading = authState.maybeWhen(
      loading: () => true,
      orElse: () => false,
    );

    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  if (initialMessage != null && initialMessage.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: switch (widget.initialMessageType) {
                          LoginMessageType.success => Colors.green.shade50,
                          LoginMessageType.warning => Colors.orange.shade50,
                          LoginMessageType.error => Colors.red.shade50,
                        },
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: switch (_flashMessageType) {
                          LoginMessageType.success => Colors.green.shade50,
                          LoginMessageType.warning => Colors.orange.shade50,
                          LoginMessageType.error => Colors.red.shade50,
                        },
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            switch (_flashMessageType) {
                              LoginMessageType.success => Icons.check_circle,
                              LoginMessageType.warning =>
                                Icons.warning_amber_rounded,
                              LoginMessageType.error => Icons.error_outline,
                            },
                            size: 20,
                            color: switch (_flashMessageType) {
                              LoginMessageType.success => Colors.green,
                              LoginMessageType.warning => Colors.orange,
                              LoginMessageType.error => Colors.red,
                            },
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              initialMessage,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.35,
                                color: switch (_flashMessageType) {
                                  LoginMessageType.success => Colors.green[900],
                                  LoginMessageType.warning =>
                                    Colors.orange[900],
                                  LoginMessageType.error => Colors.red[900],
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  // Email field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w300,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      errorStyle: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email requis';
                      if (!v.contains('@')) return 'Email invalide';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Password field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w300,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      errorStyle: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Mot de passe requis' : null,
                  ),
                  const SizedBox(height: 14),
                  // ALTCHA Widget
                  AltchaWidget(
                    key: ValueKey(_altchaWidgetVersion),
                    altchaService: _altchaService,
                    onPayloadChanged: (payload) {
                      // Usar addPostFrameCallback pour éviter setState() pendant le build
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _altchaPayload = payload;
                          });
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Mot de passe oublié ?',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Login button
                  ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Text(
                            'Connexion',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                            LoginMessageType.success => Colors.green.shade200,
                            LoginMessageType.warning => Colors.orange.shade200,
                            LoginMessageType.error => Colors.red.shade200,
                          },
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            switch (widget.initialMessageType) {
                              LoginMessageType.success => Icons.check_circle,
                              LoginMessageType.warning =>
                                Icons.warning_amber_rounded,
                              LoginMessageType.error => Icons.error_outline,
                            },
                            size: 20,
                            color: switch (widget.initialMessageType) {
                              LoginMessageType.success => Colors.green,
                              LoginMessageType.warning => Colors.orange,
                              LoginMessageType.error => Colors.red,
                            },
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              initialMessage,
                              style: TextStyle(
                                fontSize: 14,
                                height: 1.35,
                                color: switch (widget.initialMessageType) {
                                  LoginMessageType.success => Colors.green[900],
                                  LoginMessageType.warning =>
                                    Colors.orange[900],
                                  LoginMessageType.error => Colors.red[900],
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 48),
                  // Email field
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w300,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Email',
                      prefixIcon: const Icon(Icons.email_outlined, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      errorStyle: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Email requis';
                      if (!v.contains('@')) return 'Email invalide';
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),
                  // Password field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) => _submit(),
                    style: const TextStyle(
                      fontFamily: 'Outfit',
                      fontWeight: FontWeight.w300,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: const Icon(Icons.lock_outline, size: 20),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 14,
                      ),
                      errorStyle: const TextStyle(
                        fontFamily: 'Outfit',
                        fontWeight: FontWeight.w300,
                      ),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Mot de passe requis' : null,
                  ),
                  const SizedBox(height: 14),
                  // ALTCHA Widget
                  AltchaWidget(
                    key: ValueKey(_altchaWidgetVersion),
                    altchaService: _altchaService,
                    onPayloadChanged: (payload) {
                      // Usar addPostFrameCallback pour éviter setState() pendant le build
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _altchaPayload = payload;
                          });
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 8),
                  // Forgot password
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const ForgotPasswordScreen(),
                          ),
                        );
                      },
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Mot de passe oublié ?',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Login button
                  ElevatedButton(
                    onPressed: isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: isLoading
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Theme.of(context).colorScheme.onPrimary,
                            ),
                          )
                        : const Text(
                            'Connexion',
                            style: TextStyle(
                              fontFamily: 'Outfit',
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                  const SizedBox(height: 10),
                  // Register link
                  Center(
                    child: Wrap(
                      alignment: WrapAlignment.center,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        const Text(
                          'Pas encore de compte ? ',
                          style: TextStyle(fontSize: 14),
                        ),
                        GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const RegisterScreen(),
                              ),
                            );
                          },
                          child: Text(
                            'Inscrivez-vous',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w600,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Terms and Privacy text
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text.rich(
                        TextSpan(
                          style: TextStyle(
                            fontSize: 12,
                            color: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            fontFamily: 'Outfit',
                            fontWeight: FontWeight.w300,
                          ),
                          children: [
                            const TextSpan(
                              text:
                                  'En vous inscrivant ou en vous connectant, vous acceptez nos ',
                            ),
                            WidgetSpan(
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => _openPolicy(
                                    'terms-of-service',
                                    'Conditions d\'utilisation',
                                  ),
                                  child: Text(
                                    'Conditions d\'utilisation',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const TextSpan(text: ' et notre '),
                            WidgetSpan(
                              child: MouseRegion(
                                cursor: SystemMouseCursors.click,
                                child: GestureDetector(
                                  onTap: () => _openPolicy(
                                    'privacy-policy',
                                    'Politique de confidentialité',
                                  ),
                                  child: Text(
                                    'Politique de confidentialité',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      fontFamily: 'Outfit',
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  // Footer with version
                  Center(
                    child: Text(
                      '© KAYON™ 1.0.0',
                      style: TextStyle(
                        fontSize: 12,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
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
