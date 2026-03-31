import 'dart:async';
import 'package:flutter/material.dart';
import 'package:uni_links/uni_links.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../login/presentation/screens/login_screen.dart';

class EmailConfirmationHandler extends StatefulWidget {
  const EmailConfirmationHandler({super.key});

  @override
  State<EmailConfirmationHandler> createState() =>
      _EmailConfirmationHandlerState();
}

class _EmailConfirmationHandlerState extends State<EmailConfirmationHandler> {
  StreamSubscription? _sub;
  bool _loading = true;
  String? _statusMessage;
  bool _success = false;

  @override
  void initState() {
    super.initState();
    _handleInitialLink();
    _sub = uriLinkStream.listen((Uri? uri) {
      if (uri != null) _handleUri(uri);
    }, onError: (err) {});
  }

  Future<void> _handleInitialLink() async {
    final initialUri = await getInitialUri();
    if (initialUri != null) {
      _handleUri(initialUri);
    } else {
      setState(() {
        _loading = false;
        _statusMessage = 'Lien invalide.';
      });
    }
  }

  Future<void> _handleUri(Uri uri) async {
    final token = uri.queryParameters['token'];
    if (token == null) {
      setState(() {
        _loading = false;
        _statusMessage = 'Lien de confirmation invalide.';
      });
      return;
    }
    setState(() {
      _loading = true;
      _statusMessage = null;
    });
    try {
      final dio = Dio();
      final res = await dio.post(
        '${ApiConstants.baseUrl}/api/auth/confirm-email',
        queryParameters: {'token': token},
      );
      if (res.statusCode == 200) {
        setState(() {
          _loading = false;
          _success = true;
          _statusMessage = 'Votre email a été confirmé avec succès !';
        });
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreen()),
          );
        }
      } else {
        setState(() {
          _loading = false;
          _statusMessage =
              res.data['message'] ?? 'Lien invalide ou déjà utilisé.';
        });
      }
    } catch (e) {
      setState(() {
        _loading = false;
        _statusMessage = 'Erreur réseau. Veuillez réessayer plus tard.';
      });
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.07),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Image.asset('assets/images/logo.png', width: 70),
                const SizedBox(height: 24),
                if (_loading)
                  const CircularProgressIndicator()
                else ...[
                  Icon(
                    _success ? Icons.check_circle : Icons.error_outline,
                    color: _success ? Colors.green : Colors.red,
                    size: 48,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _statusMessage ?? '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _success ? Colors.green : Colors.red,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!_success)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: ElevatedButton(
                        onPressed: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                        ),
                        child: const Text('Aller à la connexion'),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
