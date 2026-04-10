import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/services/altcha_service.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../shared/widgets/altcha_widget.dart';
import '../../../../core/services/secure_storage_service.dart';
import '../../../../core/services/validation_service.dart';
import '../../../../shared/widgets/app_card.dart';
import '../../data/repositories/auth_repository_provider.dart';
import 'package:dio/dio.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _verifyFormKey = GlobalKey<FormState>();
  final _resetFormKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _recoveryCodeController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  bool _isSubmittingVerify = false;
  bool _isSubmittingReset = false;
  bool _isVerified = false;
  bool _hideNewPassword = true;
  bool _hideConfirmPassword = true;
  String? _resetToken;
  DateTime? _resetTokenExpiresAt;
  String? _altchaPayload;
  late final AltchaService _altchaService;

  @override
  void initState() {
    super.initState();

    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 10),
        sendTimeout: const Duration(seconds: 10),
      ),
    );

    _altchaService = AltchaService(dio: dio, baseUrl: ApiConstants.baseUrl);

    _prefillEmail();
  }

  Future<void> _prefillEmail() async {
    final saved = await SecureStorageService.getLastEmail();
    if (!mounted || saved == null || saved.isEmpty) {
      return;
    }

    _emailController.text = saved;
    _emailController.selection = TextSelection.fromPosition(
      TextPosition(offset: saved.length),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _recoveryCodeController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _verifyRecovery() async {
    if (!_verifyFormKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Veuillez corriger les champs requis')),
      );
      return;
    }

    if (_altchaPayload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez compléter la validation de sécurité ALTCHA'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isSubmittingVerify = true);

    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.startForgotPassword(
      email: _emailController.text.trim(),
      recoveryCode: _recoveryCodeController.text.trim(),
      altchaPayload: _altchaPayload!,
    );

    if (!mounted) {
      return;
    }

    setState(() => _isSubmittingVerify = false);

    if (!result.isSuccess || result.resetToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Vérification échouée'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isVerified = true;
      _resetToken = result.resetToken;
      _resetTokenExpiresAt = result.expiresAt;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Vérification réussie. Définissez votre nouveau mot de passe.',
        ),
      ),
    );
  }

  Future<void> _resetPassword() async {
    if (!_resetFormKey.currentState!.validate()) {
      return;
    }

    if (_resetToken == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session de reset invalide, recommencez')),
      );
      return;
    }

    setState(() => _isSubmittingReset = true);

    final authRepository = ref.read(authRepositoryProvider);
    final result = await authRepository.resetForgotPassword(
      resetToken: _resetToken!,
      newPassword: _newPasswordController.text,
    );

    if (!mounted) return;

    setState(() => _isSubmittingReset = false);

    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Échec de réinitialisation'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Mot de passe réinitialisé avec succès')),
    );

    Navigator.of(context).pop();
  }

  String? _validateNewPassword(String? value) {
    final password = value ?? '';
    if (password.isEmpty) {
      return 'Nouveau mot de passe requis';
    }
    if (password.length < 12) {
      return 'Minimum 12 caractères';
    }
    if (!RegExp(r'[A-Z]').hasMatch(password)) {
      return 'Au moins 1 majuscule requise';
    }
    if (!RegExp(r'[a-z]').hasMatch(password)) {
      return 'Au moins 1 minuscule requise';
    }
    if (!RegExp(r'[0-9]').hasMatch(password)) {
      return 'Au moins 1 chiffre requis';
    }
    if (!RegExp(r'[^a-zA-Z0-9]').hasMatch(password)) {
      return 'Au moins 1 caractère spécial requis';
    }
    return null;
  }

  String? _validateConfirmPassword(String? value) {
    if ((value ?? '').isEmpty) {
      return 'Confirmation requise';
    }
    if (value != _newPasswordController.text) {
      return 'Les mots de passe ne correspondent pas';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mot de passe oublié')),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: AppCard(
                padding: const EdgeInsets.all(24),
                child: !_isVerified
                    ? Form(
                        key: _verifyFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 80,
                                height: 80,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Récupération sécurisée',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Entrez votre email et votre code TOTP (6 chiffres) ou un code de récupération.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _emailController,
                              decoration: const InputDecoration(
                                labelText: 'Email',
                                prefixIcon: Icon(Icons.mail_outline),
                              ),
                              keyboardType: TextInputType.emailAddress,
                              validator: ValidationService.validateEmail,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _recoveryCodeController,
                              decoration: const InputDecoration(
                                labelText: 'Code TOTP ou code de récupération',
                                prefixIcon: Icon(Icons.shield_outlined),
                              ),
                              textInputAction: TextInputAction.done,
                              validator: (value) =>
                                  (value == null || value.trim().isEmpty)
                                  ? 'Code requis'
                                  : null,
                              onFieldSubmitted: (_) => _verifyRecovery(),
                            ),
                            const SizedBox(height: 14),
                            AltchaWidget(
                              altchaService: _altchaService,
                              onPayloadChanged: (payload) {
                                WidgetsBinding.instance.addPostFrameCallback((
                                  _,
                                ) {
                                  if (mounted) {
                                    setState(() {
                                      _altchaPayload = payload;
                                    });
                                  }
                                });
                              },
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSubmittingVerify
                                    ? null
                                    : _verifyRecovery,
                                child: _isSubmittingVerify
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Vérifier'),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Form(
                        key: _resetFormKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Center(
                              child: Image.asset(
                                'assets/images/logo.png',
                                width: 80,
                                height: 80,
                              ),
                            ),
                            const SizedBox(height: 32),
                            Text(
                              'Définir un nouveau mot de passe',
                              style: Theme.of(context).textTheme.headlineSmall
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              _resetTokenExpiresAt == null
                                  ? 'Choisissez un mot de passe fort.'
                                  : 'Token valide jusqu\'à ${_resetTokenExpiresAt!.hour.toString().padLeft(2, '0')}:${_resetTokenExpiresAt!.minute.toString().padLeft(2, '0')}.',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 20),
                            TextFormField(
                              controller: _newPasswordController,
                              obscureText: _hideNewPassword,
                              decoration: InputDecoration(
                                labelText: 'Nouveau mot de passe',
                                prefixIcon: const Icon(Icons.lock_outline),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _hideNewPassword = !_hideNewPassword,
                                  ),
                                  icon: Icon(
                                    _hideNewPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: _validateNewPassword,
                            ),
                            const SizedBox(height: 14),
                            TextFormField(
                              controller: _confirmPasswordController,
                              obscureText: _hideConfirmPassword,
                              decoration: InputDecoration(
                                labelText: 'Confirmer le mot de passe',
                                prefixIcon: const Icon(
                                  Icons.lock_reset_outlined,
                                ),
                                suffixIcon: IconButton(
                                  onPressed: () => setState(
                                    () => _hideConfirmPassword =
                                        !_hideConfirmPassword,
                                  ),
                                  icon: Icon(
                                    _hideConfirmPassword
                                        ? Icons.visibility_off_outlined
                                        : Icons.visibility_outlined,
                                  ),
                                ),
                              ),
                              validator: _validateConfirmPassword,
                              onFieldSubmitted: (_) => _resetPassword(),
                            ),
                            const SizedBox(height: 18),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: _isSubmittingReset
                                    ? null
                                    : _resetPassword,
                                child: _isSubmittingReset
                                    ? const SizedBox(
                                        height: 18,
                                        width: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text(
                                        'Réinitialiser le mot de passe',
                                      ),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
