import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb, debugPrint;
import 'package:uni_links/uni_links.dart';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/confirmation_login_message_storage.dart';
import '../../../login/presentation/screens/login_screen.dart';

class EmailConfirmationHandler extends StatefulWidget {
  const EmailConfirmationHandler({super.key, this.initialUri});

  final Uri? initialUri;

  @override
  State<EmailConfirmationHandler> createState() =>
      _EmailConfirmationHandlerState();
}

class _EmailConfirmationHandlerState extends State<EmailConfirmationHandler> {
  StreamSubscription? _sub;
  bool _loading = true;
  String? _statusMessage;
  bool _success = false;
  bool _alreadyActive = false;

  bool _isAlreadyActiveMessage(String? message) {
    if (message == null || message.trim().isEmpty) return false;
    final normalized = message.toLowerCase();
    final mentionsAlready =
        normalized.contains('deja') ||
        normalized.contains('déjà') ||
        normalized.contains('already') ||
        normalized.contains('used') ||
        normalized.contains('utilis');

    final mentionsConfirmationState =
        normalized.contains('confirm') ||
        normalized.contains('active') ||
        normalized.contains('actif');

    return mentionsAlready && mentionsConfirmationState;
  }

  String? _normalizeMessage(String? message) {
    final normalized = message?.trim();
    if (normalized == null || normalized.isEmpty) return null;
    return normalized;
  }

  String? _extractResponseMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final topLevel = _normalizeMessage(data['message'] as String?);
      if (topLevel != null) return topLevel;

      final nested = data['data'];
      if (nested is Map<String, dynamic>) {
        return _normalizeMessage(nested['message'] as String?);
      }
    }
    return null;
  }

  String _successLoginMessage() {
    return 'Votre email a été confirmé avec succès. Vous pouvez vous connecter maintenant.';
  }

  String _alreadyActiveMessage() {
    return 'Votre compte est déjà actif. Vous pouvez vous connecter maintenant.';
  }

  String _invalidLinkMessage() {
    return 'Lien de confirmation invalide ou déjà utilisé.';
  }

  Future<void> _goToLogin({
    required String message,
    required LoginMessageType type,
  }) async {
    if (!mounted) return;
    await saveConfirmationLoginMessage(message: message, type: type.name);
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) =>
            LoginScreen(initialMessage: message, initialMessageType: type),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    if (kIsWeb) {
      _handleUri(widget.initialUri ?? Uri.base);
      return;
    }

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
      _alreadyActive = false;
    });

    final baseUrl = ApiConstants.baseUrl.trim().replaceAll(RegExp(r'/$'), '');
    final endpoint = baseUrl.isEmpty
        ? '/api/users/confirm-email'
        : baseUrl.endsWith('/api')
        ? '$baseUrl/users/confirm-email'
        : '$baseUrl/api/users/confirm-email';

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 40),
          receiveTimeout: const Duration(seconds: 40),
        ),
      );
      final res = await dio.get(endpoint, queryParameters: {'token': token});
      if (res.statusCode == 200) {
        final responseMessage = _extractResponseMessage(res.data);
        final alreadyActive = _isAlreadyActiveMessage(responseMessage);

        setState(() {
          _loading = false;
          _success = !alreadyActive;
          _alreadyActive = alreadyActive;
          _statusMessage = alreadyActive
              ? _alreadyActiveMessage()
              : (responseMessage ?? _successLoginMessage());
        });

        await Future.delayed(const Duration(seconds: 2));
        await _goToLogin(
          message:
              _statusMessage ??
              (alreadyActive
                  ? _alreadyActiveMessage()
                  : _successLoginMessage()),
          type: alreadyActive
              ? LoginMessageType.warning
              : LoginMessageType.success,
        );
      } else {
        final responseMessage = _extractResponseMessage(res.data);
        final alreadyActive = _isAlreadyActiveMessage(responseMessage);

        setState(() {
          _loading = false;
          _alreadyActive = alreadyActive;
          _statusMessage = alreadyActive
              ? _alreadyActiveMessage()
              : (responseMessage ?? _invalidLinkMessage());
        });
      }
    } on DioException catch (e) {
      final responseMessage = _extractResponseMessage(e.response?.data);

      debugPrint(
        '[EmailConfirm] Request failed: status=${e.response?.statusCode}, endpoint=$endpoint, error=${e.message}',
      );

      final alreadyActive = _isAlreadyActiveMessage(responseMessage);

      setState(() {
        _loading = false;
        _alreadyActive = alreadyActive;
        _statusMessage = alreadyActive
            ? _alreadyActiveMessage()
            : (responseMessage ??
                  (e.type == DioExceptionType.connectionError ||
                          e.type == DioExceptionType.connectionTimeout
                      ? 'Erreur de connexion au serveur. Vérifiez votre connexion Internet.'
                      : _invalidLinkMessage()));
      });

      await Future.delayed(const Duration(seconds: 3));
      await _goToLogin(
        message: _statusMessage ?? _invalidLinkMessage(),
        type: alreadyActive ? LoginMessageType.warning : LoginMessageType.error,
      );
    } catch (_) {
      setState(() {
        _loading = false;
        _alreadyActive = false;
        _statusMessage = 'Erreur inattendue. Veuillez réessayer plus tard.';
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
                    _success
                        ? Icons.check_circle
                        : (_alreadyActive
                              ? Icons.warning_amber_rounded
                              : Icons.error_outline),
                    color: _success
                        ? Colors.green
                        : (_alreadyActive ? Colors.orange : Colors.red),
                    size: 48,
                  ),
                  const SizedBox(height: 18),
                  Text(
                    _statusMessage ?? '',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: _success
                          ? Colors.green
                          : (_alreadyActive ? Colors.orange : Colors.red),
                    ),
                    textAlign: TextAlign.center,
                  ),
                  if (!_success || _alreadyActive)
                    Padding(
                      padding: const EdgeInsets.only(top: 24),
                      child: ElevatedButton(
                        onPressed: () => _goToLogin(
                          message:
                              _statusMessage ??
                              (_alreadyActive
                                  ? _alreadyActiveMessage()
                                  : _invalidLinkMessage()),
                          type: _alreadyActive
                              ? LoginMessageType.warning
                              : LoginMessageType.error,
                        ),
                        child: const Text('Se connecter'),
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
