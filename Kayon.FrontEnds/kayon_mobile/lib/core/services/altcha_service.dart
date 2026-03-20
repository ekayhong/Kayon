import 'dart:convert';
import 'dart:isolate';
import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

/// Classe pour passer les paramètres au calcul d'isolate
class _ChallengeParams {
  final String salt;
  final String challenge;
  final int maxNumber;

  _ChallengeParams({
    required this.salt,
    required this.challenge,
    required this.maxNumber,
  });
}

/// Fonction top-level exécutée dans un isolate pour ne pas bloquer l'UI
int _solveChallengeIsolate(_ChallengeParams params) {
  for (int number = 0; number < params.maxNumber; number++) {
    final testString = '${params.salt}$number';
    final bytes = utf8.encode(testString);
    final hash = sha256.convert(bytes);

    if (hash.toString() == params.challenge) {
      return number; // Challenge résolu!
    }
  }

  throw Exception('Impossible de résoudre le challenge');
}

/// Version web-safe: même calcul, mais exécuté par petits lots
/// pour rester compatible avec dart4web (sans dart:isolate).
Future<int> _solveChallengeWeb(_ChallengeParams params) async {
  const batchSize = 2000;

  for (int number = 0; number < params.maxNumber; number++) {
    final testString = '${params.salt}$number';
    final bytes = utf8.encode(testString);
    final hash = sha256.convert(bytes);

    if (hash.toString() == params.challenge) {
      return number;
    }

    if (number > 0 && number % batchSize == 0) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  throw Exception('Impossible de résoudre le challenge');
}

class AltchaChallenge {
  final String algorithm;
  final String challenge;
  final int maxNumber;
  final String salt;
  final String signature;
  final int expiresAt;

  AltchaChallenge({
    required this.algorithm,
    required this.challenge,
    required this.maxNumber,
    required this.salt,
    required this.signature,
    required this.expiresAt,
  });

  factory AltchaChallenge.fromJson(Map<String, dynamic> json) {
    return AltchaChallenge(
      algorithm: json['algorithm'] ?? 'SHA-256',
      challenge: json['challenge'] ?? '',
      maxNumber: json['maxNumber'] ?? 100000,
      salt: json['salt'] ?? '',
      signature: json['signature'] ?? '',
      expiresAt: json['expiresAt'] ?? 0,
    );
  }
}

class AltchaPayload {
  final String algorithm;
  final String challenge;
  final int number;
  final String salt;
  final String signature;
  final int expiresAt;

  AltchaPayload({
    required this.algorithm,
    required this.challenge,
    required this.number,
    required this.salt,
    required this.signature,
    required this.expiresAt,
  });

  String toJson() {
    return jsonEncode({
      'algorithm': algorithm,
      'challenge': challenge,
      'number': number,
      'salt': salt,
      'signature': signature,
      'expiresAt': expiresAt,
    });
  }
}

class AltchaService {
  final Dio _dio;
  final String baseUrl;

  AltchaService({required Dio dio, required this.baseUrl}) : _dio = dio;

  /// Récupère un challenge depuis le backend
  Future<AltchaChallenge> getChallenge() async {
    try {
      debugPrint('📡 Fetching challenge from: $baseUrl/api/altcha/challenge');
      final response = await _dio.get(
        '$baseUrl/api/altcha/challenge',
        options: Options(
          connectTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
      debugPrint('✅ Challenge fetched successfully');
      debugPrint('📦 Challenge response: ${response.data}');
      final challenge = AltchaChallenge.fromJson(response.data);
      debugPrint(
        '🔍 Parsed challenge - expiresAt: ${challenge.expiresAt}, signature: ${challenge.signature.substring(0, 16)}...',
      );
      return challenge;
    } on DioException catch (e) {
      debugPrint('❌ DioException: ${e.type} - ${e.message}');
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw Exception('Délai dépassé: impossible de récupérer le challenge');
      }
      throw Exception('Erreur réseau: ${e.message}');
    } catch (e) {
      debugPrint('❌ Exception: $e');
      throw Exception('Erreur lors de la récupération du challenge: $e');
    }
  }

  /// Résout le challenge en trouvant le bon nombre (exécuté en isolate)
  Future<AltchaPayload> solveChallenge(AltchaChallenge challenge) async {
    debugPrint(
      '🔐 Début résolution challenge - maxNumber: ${challenge.maxNumber}, challenge: ${challenge.challenge.substring(0, 16)}...',
    );
    final startTime = DateTime.now();

    try {
      final params = _ChallengeParams(
        salt: challenge.salt,
        challenge: challenge.challenge,
        maxNumber: challenge.maxNumber,
      );

      final solvedNumber =
          await (kIsWeb
                  ? _solveChallengeWeb(params)
                  : Isolate.run(() => _solveChallengeIsolate(params)))
              .timeout(
                const Duration(seconds: 60),
                onTimeout: () {
                  throw Exception('Résolution du challenge expirée (>60s)');
                },
              );

      final duration = DateTime.now().difference(startTime);
      debugPrint('✅ Challenge résolu en $duration - nombre: $solvedNumber');

      return AltchaPayload(
        algorithm: challenge.algorithm,
        challenge: challenge.challenge,
        number: solvedNumber,
        salt: challenge.salt,
        signature: challenge.signature,
        expiresAt: challenge.expiresAt,
      );
    } catch (e) {
      debugPrint('❌ Erreur résolution challenge: $e');
      rethrow;
    }
  }
}
