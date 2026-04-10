import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../login/data/repositories/auth_repository_provider.dart';

class RecoverySetupScreen extends ConsumerStatefulWidget {
  const RecoverySetupScreen({super.key});

  @override
  ConsumerState<RecoverySetupScreen> createState() =>
      _RecoverySetupScreenState();
}

class _RecoverySetupScreenState extends ConsumerState<RecoverySetupScreen> {
  bool _isLoading = false;
  bool _isConfigured = false;
  String? _secret;
  String? _otpauthUri;
  List<String> _codes = const [];

  Future<void> _configureRecovery() async {
    setState(() => _isLoading = true);

    final repo = ref.read(authRepositoryProvider);
    final result = await repo.setupPasswordRecovery();

    if (!mounted) {
      return;
    }

    setState(() => _isLoading = false);

    if (!result.isSuccess) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.errorMessage ?? 'Erreur de configuration'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isConfigured = true;
      _secret = result.secret;
      _otpauthUri = result.otpauthUri;
      _codes = result.recoveryCodes ?? const [];
    });
  }

  Future<void> _copyText(String value, String label) async {
    await Clipboard.setData(ClipboardData(text: value));
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$label copié dans le presse-papier')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Récupération sans email')),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(
            'Sécurisez la récupération de votre compte',
            style: Theme.of(
              context,
            ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 12),
          Text(
            'Cette configuration génère un secret TOTP et des codes de secours à usage unique. Sauvegardez-les hors ligne.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 20),
          if (!_isConfigured)
            FilledButton.icon(
              onPressed: _isLoading ? null : _configureRecovery,
              icon: _isLoading
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.security),
              label: Text(
                _isLoading
                    ? 'Configuration en cours...'
                    : 'Activer la récupération',
              ),
            ),
          if (_isConfigured) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Secret TOTP',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  SelectableText(_secret ?? ''),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _secret == null
                        ? null
                        : () => _copyText(_secret!, 'Secret TOTP'),
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copier le secret'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'URI OTP (pour application Authenticator)',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if ((_otpauthUri ?? '').isNotEmpty)
                    Center(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: QrImageView(
                          data: _otpauthUri!,
                          size: 180,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                  if ((_otpauthUri ?? '').isNotEmpty)
                    const SizedBox(height: 12),
                  SelectableText(_otpauthUri ?? ''),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _otpauthUri == null
                        ? null
                        : () => _copyText(_otpauthUri!, 'URI OTP'),
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copier l’URI'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.tertiaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Codes de secours (usage unique)',
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._codes.map(
                    (code) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: SelectableText(code),
                    ),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _codes.isEmpty
                        ? null
                        : () =>
                              _copyText(_codes.join('\n'), 'Codes de secours'),
                    icon: const Icon(Icons.copy_outlined),
                    label: const Text('Copier les codes'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Important: ces codes sont affichés une seule fois. Conservez-les dans un coffre-fort numérique ou hors ligne.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('J\'ai sauvegardé mes codes'),
            ),
          ],
        ],
      ),
    );
  }
}
