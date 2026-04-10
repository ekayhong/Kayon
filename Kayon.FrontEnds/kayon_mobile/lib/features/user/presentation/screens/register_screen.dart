import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../login/presentation/providers/auth_providers.dart';
import '../../../../shared/widgets/civility_dropdown_field.dart';
import '../../../../shared/widgets/email_text_form_field.dart';
import '../../../../shared/widgets/phone_input_field.dart';
import '../../../../shared/widgets/altcha_widget.dart';
import '../../../../core/services/altcha_service.dart';
import '../../../../core/constants/api_constants.dart';
import 'package:dio/dio.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedCivility;
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _isLoading = false;
  String? _errorMessage;

  String? _altchaPayload;
  final int _altchaWidgetVersion = 0;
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
    _altchaService = AltchaService(
      dio: dio,
      baseUrl: ApiConstants.baseUrl, // Utilisez l'URL de base de votre API
    );
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    if (_altchaPayload == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez compléter la validation de sécurité (captcha)',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }
    final signupUseCase = ref.read(signupUseCaseProvider);
    final result = await signupUseCase(
      civility: _selectedCivility ?? '',
      firstName: _firstNameController.text.trim(),
      lastName: _lastNameController.text.trim(),
      email: _emailController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      password: _passwordController.text,
      address: null,
      altchaPayload: _altchaPayload,
    );
    setState(() => _isLoading = false);
    if (!mounted) return;
    if (result.isSuccess) {
      final emailSent = result.extra?['emailSent'] ?? true;
      if (emailSent == false) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              "Attention : l'email de confirmation n'a pas pu être envoyé. Merci de contacter le support ou de réessayer plus tard.",
            ),
            backgroundColor: Colors.orange,
          ),
        );
        Navigator.of(context).pop();
      } else {
        final email = _emailController.text.trim();
        await showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('Inscription réussie'),
            content: Text(
              "Un email a été envoyé à $email. Veuillez vérifier votre boîte mail et cliquer sur le lien de confirmation pour activer votre compte.",
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Ferme la boîte de dialogue
                  Navigator.of(context).pop(); // Retour à l'écran précédent
                },
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    } else {
      setState(() {
        _errorMessage = result.errorMessage ?? "Erreur lors de l'inscription";
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inscription')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Logo Kayon (identique à login)
                  Center(
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 80,
                      height: 80,
                    ),
                  ),
                  const SizedBox(height: 32),
                  CivilityDropdownField(
                    value: _selectedCivility,
                    onChanged: (v) => setState(() => _selectedCivility = v),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Civilité requise' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _firstNameController,
                    decoration: const InputDecoration(
                      labelText: 'Prénom',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Prénom requis' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _lastNameController,
                    decoration: const InputDecoration(
                      labelText: 'Nom',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Nom requis' : null,
                  ),
                  const SizedBox(height: 14),
                  PhoneInputField(
                    controller: _phoneController,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Téléphone requis' : null,
                  ),
                  const SizedBox(height: 14),
                  const SizedBox(height: 14),
                  EmailTextFormField(
                    controller: _emailController,
                    hintText: 'exemple@domaine.com',
                    helperText:
                        'Utilisez une adresse valide pour recevoir les notifications.',
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Mot de passe',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Mot de passe requis' : null,
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: _confirmPasswordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Confirmer le mot de passe',
                      prefixIcon: Icon(Icons.lock_outline),
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Confirmation requise';
                      if (v != _passwordController.text) {
                        return 'Les mots de passe ne correspondent pas';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  if (_errorMessage != null) ...[
                    Text(
                      _errorMessage!,
                      style: const TextStyle(
                        color: Colors.red,
                        fontWeight: FontWeight.w600,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                  ],
                  // ALTCHA Widget
                  AltchaWidget(
                    key: ValueKey(_altchaWidgetVersion),
                    altchaService: _altchaService,
                    onPayloadChanged: (payload) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          setState(() {
                            _altchaPayload = payload;
                          });
                        }
                      });
                    },
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Créer un compte'),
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
