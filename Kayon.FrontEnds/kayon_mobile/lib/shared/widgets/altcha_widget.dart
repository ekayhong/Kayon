import 'package:flutter/material.dart';
import '../../core/services/altcha_service.dart';

enum AltchaState { idle, loading, solving, solved, error }

class AltchaWidget extends StatefulWidget {
  final AltchaService altchaService;
  final ValueChanged<String?> onPayloadChanged;

  const AltchaWidget({
    super.key,
    required this.altchaService,
    required this.onPayloadChanged,
  });

  @override
  State<AltchaWidget> createState() => _AltchaWidgetState();
}

class _AltchaWidgetState extends State<AltchaWidget> {
  AltchaState _state = AltchaState.idle;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadAndSolveChallenge();
  }

  Future<void> _loadAndSolveChallenge() async {
    setState(() {
      _state = AltchaState.loading;
      _errorMessage = null;
    });
    widget.onPayloadChanged(null);

    try {
      debugPrint('🔐 Starting ALTCHA challenge process');

      // Récupérer le challenge avec timeout
      final challenge = await widget.altchaService.getChallenge().timeout(
        const Duration(seconds: 15),
        onTimeout: () {
          throw Exception('Timeout fetching challenge (>15s)');
        },
      );

      if (!mounted) return;

      setState(() {
        _state = AltchaState.solving;
      });

      debugPrint('🔐 Challenge fetched, now solving...');

      // Résoudre le challenge avec timeout
      final payload = await widget.altchaService
          .solveChallenge(challenge)
          .timeout(
            const Duration(seconds: 90),
            onTimeout: () {
              throw Exception('Timeout solving challenge (>90s)');
            },
          );

      if (!mounted) return;

      final payloadJson = payload.toJson();
      setState(() {
        _state = AltchaState.solved;
      });
      debugPrint('✅ ALTCHA challenge solved successfully');
      debugPrint(
        '📤 ALTCHA payload: ${payloadJson.substring(0, payloadJson.length > 200 ? 200 : payloadJson.length)}...',
      );
      widget.onPayloadChanged(payloadJson);
    } catch (e) {
      if (!mounted) return;

      debugPrint('❌ ALTCHA error: $e');
      setState(() {
        _state = AltchaState.error;
        _errorMessage = e.toString();
      });
      widget.onPayloadChanged(null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isBusy =
        _state == AltchaState.loading || _state == AltchaState.solving;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: _getBackgroundColor(),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: _getBorderColor(), width: 1),
      ),
      child: Row(
        children: [
          _buildIcon(),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _getStatusText(),
                  style: TextStyle(
                    fontFamily: 'Outfit',
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: _getTextColor(),
                  ),
                ),
                if (_state == AltchaState.solving) ...[
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: null,
                    backgroundColor: Colors.grey[200],
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
                if (_state == AltchaState.error) ...[
                  const SizedBox(height: 4),
                  Text(
                    _errorMessage ?? 'Erreur inconnue',
                    style: TextStyle(
                      fontFamily: 'Outfit',
                      fontSize: 11,
                      color: Colors.red[700],
                    ),
                  ),
                ],
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            onPressed: isBusy ? null : _loadAndSolveChallenge,
            tooltip: isBusy
                ? 'Résolution en cours...'
                : 'Régénérer le challenge',
          ),
        ],
      ),
    );
  }

  Color _getBackgroundColor() {
    switch (_state) {
      case AltchaState.idle:
      case AltchaState.loading:
      case AltchaState.solving:
        return Colors.grey[50]!;
      case AltchaState.solved:
        return Colors.green[50]!;
      case AltchaState.error:
        return Colors.red[50]!;
    }
  }

  Color _getBorderColor() {
    switch (_state) {
      case AltchaState.idle:
      case AltchaState.loading:
      case AltchaState.solving:
        return Colors.grey[300]!;
      case AltchaState.solved:
        return Colors.green[300]!;
      case AltchaState.error:
        return Colors.red[300]!;
    }
  }

  Color _getTextColor() {
    switch (_state) {
      case AltchaState.idle:
      case AltchaState.loading:
      case AltchaState.solving:
        return Colors.grey[700]!;
      case AltchaState.solved:
        return Colors.green[700]!;
      case AltchaState.error:
        return Colors.red[700]!;
    }
  }

  Widget _buildIcon() {
    switch (_state) {
      case AltchaState.idle:
      case AltchaState.loading:
        return const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case AltchaState.solving:
        return const SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
      case AltchaState.solved:
        return Icon(Icons.check_circle, color: Colors.green[700], size: 20);
      case AltchaState.error:
        return Icon(Icons.error, color: Colors.red[700], size: 20);
    }
  }

  String _getStatusText() {
    switch (_state) {
      case AltchaState.idle:
        return 'Préparation de la vérification...';
      case AltchaState.loading:
        return 'Vérification de sécurité en cours...';
      case AltchaState.solving:
        return 'Analyse anti-robot...';
      case AltchaState.solved:
        return 'Vérification réussie !';
      case AltchaState.error:
        return 'Erreur de vérification. Veuillez réessayer.';
    }
  }
}
