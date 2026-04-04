import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../domain/entities/social_entities.dart';
import '../providers/social_media_providers.dart';
import '../widgets/facebook_oauth_webview.dart';
import '../widgets/social_ui_kit.dart';

/// Wizard 3 étapes — Option B (app Kayon unique).
/// Étape 1 : Connexion OAuth (l'agence clique "Connecter avec Facebook")
/// Étape 2 : Sélection de la Page
/// Étape 3 : Templates de publication
class FacebookConfigPage extends ConsumerStatefulWidget {
  final String agencyId;
  final String agencyName;

  const FacebookConfigPage({
    super.key,
    required this.agencyId,
    required this.agencyName,
  });

  @override
  ConsumerState<FacebookConfigPage> createState() => _FacebookConfigPageState();
}

class _FacebookConfigPageState extends ConsumerState<FacebookConfigPage> {
  int _step = 0;

  // Step 1
  bool _oauthLoading = false;
  String? _oauthError;

  // Step 2
  List<FacebookPage> _pages = [];
  FacebookPage? _selectedPage;
  bool _savingPage = false;

  // Step 3
  final _templateCtrl = TextEditingController(
    text: FacebookPostTemplate.defaultTemplate.textTemplate,
  );
  final _ctaCtrl = TextEditingController(
    text: FacebookPostTemplate.defaultTemplate.defaultCta,
  );
  final _hashtagsCtrl = TextEditingController(
    text: FacebookPostTemplate.defaultTemplate.hashtags.join(' '),
  );
  final _webOAuthCodeCtrl = TextEditingController();
  bool _saving = false;
  bool _testPublishing = false;
  String? _testResult;

  String _asUiError(Object e) {
    final text = e.toString().replaceFirst('Exception: ', '').trim();
    if (text.contains('401') || text.contains('Unauthorized')) {
      return 'Session expirée ou accès non autorisé. Veuillez vous reconnecter.';
    }
    return text.isEmpty ? 'Une erreur est survenue. Réessayez.' : text;
  }

  @override
  void initState() {
    super.initState();
    _loadExistingConfig();
  }

  @override
  void dispose() {
    _templateCtrl.dispose();
    _ctaCtrl.dispose();
    _hashtagsCtrl.dispose();
    _webOAuthCodeCtrl.dispose();
    super.dispose();
  }

  Future<void> _completeOAuthWithCode(String code) async {
    final pages = await ref
        .read(exchangeFacebookOAuthCodeUseCaseProvider)
        .call(code, widget.agencyId);

    if (!mounted) return;
    setState(() {
      _pages = pages;
      _step = 1;
    });
  }

  Future<void> _loadExistingConfig() async {
    try {
      final config = await ref
          .read(getFacebookConfigUseCaseProvider)
          .call(widget.agencyId);
      if (!mounted) return;
      if (config.isConfigured) setState(() => _step = 2);
    } catch (_) {}
  }

  Future<void> _startOAuth() async {
    setState(() {
      _oauthLoading = true;
      _oauthError = null;
    });

    try {
      // Récupérer l'URL OAuth depuis le backend (App ID géré côté serveur)
      final result = await ref
          .read(getFacebookOAuthUrlUseCaseProvider)
          .call(widget.agencyId);

      final authUrl = result['url'] as String?;
      final redirectUri = result['redirectUri'] as String?;

      if (authUrl == null || redirectUri == null) {
        setState(() => _oauthError = 'URL OAuth invalide.');
        return;
      }

      if (kIsWeb) {
        final opened = await launchUrl(
          Uri.parse(authUrl),
          webOnlyWindowName: '_blank',
        );

        if (!mounted) return;
        setState(
          () => _oauthError = opened
              ? 'Onglet OAuth ouvert. Après validation Facebook, copiez le paramètre "code" dans l\'URL de retour puis collez-le ci-dessous.'
              : 'Impossible d\'ouvrir la fenêtre Facebook. Autorisez les popups puis réessayez.',
        );
        return;
      }

      if (!mounted) return;

      // Ouvrir le WebView OAuth
      final code = await Navigator.push<String?>(
        context,
        MaterialPageRoute(
          builder: (_) =>
              FacebookOAuthWebView(authUrl: authUrl, redirectUri: redirectUri),
        ),
      );

      if (!mounted) return;

      if (code == null) {
        setState(() => _oauthError = 'Connexion annulée.');
        return;
      }

      await _completeOAuthWithCode(code);
    } catch (e) {
      if (mounted) setState(() => _oauthError = _asUiError(e));
    } finally {
      if (mounted) setState(() => _oauthLoading = false);
    }
  }

  Future<void> _savePage() async {
    if (_selectedPage == null) return;
    setState(() => _savingPage = true);
    try {
      await ref
          .read(saveFacebookConfigUseCaseProvider)
          .call(
            agencyId: widget.agencyId,
            pageId: _selectedPage!.id,
            pageName: _selectedPage!.name,
            pageAccessToken: _selectedPage!.pageAccessToken,
          );
      if (!mounted) return;
      setState(() => _step = 2);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _savingPage = false);
    }
  }

  Future<void> _testPublish() async {
    setState(() {
      _testPublishing = true;
      _testResult = null;
    });
    try {
      final result = await ref
          .read(testFacebookPublishUseCaseProvider)
          .call(widget.agencyId);
      if (!mounted) return;
      setState(
        () => _testResult = result['success'] == true
            ? '✅ Publication test réussie'
            : '❌ ${result['message']}',
      );
    } catch (e) {
      if (mounted) setState(() => _testResult = '❌ $e');
    } finally {
      if (mounted) setState(() => _testPublishing = false);
    }
  }

  Future<void> _saveTemplate() async {
    setState(() => _saving = true);
    try {
      final hashtags = _hashtagsCtrl.text
          .split(RegExp(r'[\s,]+'))
          .map((h) => h.replaceAll('#', '').trim())
          .where((h) => h.isNotEmpty)
          .toList();

      // Récupérer la page déjà sauvegardée pour avoir le pageId
      final config = await ref
          .read(getFacebookConfigUseCaseProvider)
          .call(widget.agencyId);

      await ref
          .read(saveFacebookConfigUseCaseProvider)
          .call(
            agencyId: widget.agencyId,
            pageId: config.pageId ?? '',
            pageName: config.pageName,
            postTemplate: FacebookPostTemplate(
              textTemplate: _templateCtrl.text,
              defaultCta: _ctaCtrl.text.trim(),
              hashtags: hashtags,
            ),
          );

      if (!mounted) return;
      ref.invalidate(facebookConfigProvider(widget.agencyId));
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Configuration Facebook sauvegardée')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Erreur: $e')));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: SocialPalette.coldBackground,
      appBar: AppBar(
        backgroundColor: SocialPalette.coldBackground,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Publier sur Facebook', style: TextStyle(fontSize: 16)),
            Text(
              widget.agencyName,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          _StepIndicator(currentStep: _step),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: [_buildStep1(), _buildStep2(), _buildStep3()][_step],
            ),
          ),
        ],
      ),
    );
  }

  // ─── Step 1 : Connexion OAuth ─────────────────────────────────────────────

  Widget _buildStep1() {
    const fbBlue = Color(0xFF1877F2);
    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.facebook,
            color: fbBlue,
            title: 'Connecter votre Page Facebook',
            subtitle: 'Autorisez Kayon à publier sur votre Page en un clic.',
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: fbBlue.withValues(alpha: 0.06),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: fbBlue.withValues(alpha: 0.2)),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Ce que Kayon demande :',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                SizedBox(height: 8),
                _PermissionRow(label: 'Lire vos Pages Facebook'),
                _PermissionRow(label: 'Publier sur votre Page'),
                _PermissionRow(label: 'Lire les statistiques de la Page'),
              ],
            ),
          ),
          if (kIsWeb) ...[
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.4)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.public_rounded, color: Colors.orange, size: 18),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Mode Web: cliquez sur "Connecter", validez Facebook dans l\'onglet ouvert, puis collez le code reçu.',
                      style: TextStyle(color: Colors.orange, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _webOAuthCodeCtrl,
              decoration: const InputDecoration(
                labelText: 'Code OAuth (URL callback)',
                hintText: 'Collez la valeur du paramètre code',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: OutlinedButton.icon(
                onPressed: _oauthLoading
                    ? null
                    : () async {
                        final code = _webOAuthCodeCtrl.text.trim();
                        if (code.isEmpty) {
                          setState(
                            () => _oauthError =
                                'Veuillez coller le code OAuth depuis l\'URL de callback.',
                          );
                          return;
                        }

                        setState(() {
                          _oauthLoading = true;
                          _oauthError = null;
                        });

                        try {
                          await _completeOAuthWithCode(code);
                        } catch (e) {
                          if (mounted) {
                            setState(() => _oauthError = _asUiError(e));
                          }
                        } finally {
                          if (mounted) {
                            setState(() => _oauthLoading = false);
                          }
                        }
                      },
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Valider le code'),
              ),
            ),
          ],
          if (_oauthError != null) ...[
            const SizedBox(height: 12),
            Text(
              _oauthError!,
              style: const TextStyle(color: SocialPalette.danger),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: _oauthLoading ? null : _startOAuth,
              icon: _oauthLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.login_rounded),
              label: const Text('Connecter avec Facebook'),
              style: FilledButton.styleFrom(
                backgroundColor: fbBlue,
                minimumSize: const Size(0, 48),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ─── Step 2 : Sélection de la Page ───────────────────────────────────────

  Widget _buildStep2() {
    const fbBlue = Color(0xFF1877F2);
    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _SectionHeader(
            icon: Icons.pages_rounded,
            color: fbBlue,
            title: 'Choisissez votre Page',
            subtitle: 'Sélectionnez la Page sur laquelle publier vos biens.',
          ),
          const SizedBox(height: 20),
          if (_pages.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Aucune Page trouvée. Assurez-vous d\'être administrateur d\'une Page Facebook.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: SocialPalette.subtitle),
                ),
              ),
            )
          else
            RadioGroup<FacebookPage>(
              groupValue: _selectedPage,
              onChanged: (v) => setState(() => _selectedPage = v),
              child: Column(
                children: _pages
                    .map(
                      (page) => RadioListTile<FacebookPage>(
                        value: page,
                        title: Text(
                          page.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: page.category != null
                            ? Text(
                                page.category!,
                                style: const TextStyle(
                                  color: SocialPalette.subtitle,
                                  fontSize: 12,
                                ),
                              )
                            : null,
                        activeColor: fbBlue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: (_selectedPage == null || _savingPage)
                  ? null
                  : _savePage,
              icon: _savingPage
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.check_rounded),
              label: const Text('Utiliser cette Page'),
              style: FilledButton.styleFrom(
                backgroundColor: fbBlue,
                minimumSize: const Size(0, 48),
              ),
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: () => setState(() => _step = 0),
            icon: const Icon(Icons.arrow_back, size: 16),
            label: const Text('Reconnecter'),
          ),
        ],
      ),
    );
  }

  // ─── Step 3 : Templates + Test ────────────────────────────────────────────

  Widget _buildStep3() {
    final scheme = Theme.of(context).colorScheme;
    const fbBlue = Color(0xFF1877F2);

    return Column(
      children: [
        // Statut connexion
        FrostedBoard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                icon: Icons.check_circle_rounded,
                color: SocialPalette.success,
                title: 'Page connectée',
                subtitle:
                    'Votre Page Facebook est prête à recevoir des publications.',
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _testPublishing ? null : _testPublish,
                    icon: _testPublishing
                        ? const SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.send_rounded, size: 16),
                    label: const Text('Tester la publication'),
                  ),
                  const SizedBox(width: 12),
                  TextButton.icon(
                    onPressed: () => setState(() => _step = 0),
                    icon: const Icon(Icons.refresh, size: 16),
                    label: const Text('Reconnecter'),
                  ),
                ],
              ),
              if (_testResult != null) ...[
                const SizedBox(height: 10),
                Text(
                  _testResult!,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 16),
        // Templates
        FrostedBoard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SectionHeader(
                icon: Icons.article_rounded,
                color: fbBlue,
                title: 'Modèle de publication',
                subtitle:
                    'Texte par défaut utilisé lors de la publication d\'un bien.',
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Variables: {nom_bien} {ville} {surface} {prix} {description_courte} {url_bien}',
                  style: TextStyle(fontSize: 11, fontFamily: 'monospace'),
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _templateCtrl,
                maxLines: 5,
                decoration: const InputDecoration(
                  labelText: 'Texte par défaut',
                  alignLabelWithHint: true,
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _ctaCtrl,
                decoration: const InputDecoration(
                  labelText: 'Call-to-Action',
                  prefixIcon: Icon(Icons.touch_app_rounded),
                ),
              ),
              const SizedBox(height: 10),
              TextFormField(
                controller: _hashtagsCtrl,
                decoration: const InputDecoration(
                  labelText: 'Hashtags (séparés par espace)',
                  prefixIcon: Icon(Icons.tag),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: _saving ? null : _saveTemplate,
                  icon: _saving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded),
                  label: const Text('Sauvegarder'),
                  style: FilledButton.styleFrom(
                    backgroundColor: fbBlue,
                    minimumSize: const Size(0, 48),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─── Widgets helpers ──────────────────────────────────────────────────────────

class _StepIndicator extends StatelessWidget {
  final int currentStep;
  const _StepIndicator({required this.currentStep});

  static const _labels = ['Connexion', 'Page', 'Templates'];

  @override
  Widget build(BuildContext context) {
    const fbBlue = Color(0xFF1877F2);
    return Container(
      color: SocialPalette.boardSurface,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
      child: Row(
        children: List.generate(_labels.length * 2 - 1, (i) {
          if (i.isOdd) {
            return Expanded(
              child: Container(
                height: 2,
                color: i ~/ 2 < currentStep ? fbBlue : SocialPalette.border,
              ),
            );
          }
          final step = i ~/ 2;
          final done = step < currentStep;
          final active = step == currentStep;
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: done || active ? fbBlue : SocialPalette.border,
                ),
                child: Center(
                  child: done
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : Text(
                          '${step + 1}',
                          style: TextStyle(
                            color: active
                                ? Colors.white
                                : SocialPalette.subtitle,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                _labels[step],
                style: TextStyle(
                  fontSize: 11,
                  color: active ? fbBlue : SocialPalette.subtitle,
                  fontWeight: active ? FontWeight.w700 : FontWeight.normal,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;

  const _SectionHeader({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  color: SocialPalette.title,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(
                  fontSize: 12,
                  color: SocialPalette.subtitle,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _PermissionRow extends StatelessWidget {
  final String label;
  const _PermissionRow({required this.label});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            size: 16,
            color: SocialPalette.success,
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(fontSize: 13, color: SocialPalette.subtitle),
          ),
        ],
      ),
    );
  }
}
