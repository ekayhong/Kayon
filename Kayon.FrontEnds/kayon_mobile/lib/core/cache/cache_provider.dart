import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Classe utilitaire pour gérer les caches avec TTL
/// Fournit des méthodes pour appliquer un cache à n'importe quel FutureProvider
class CacheHelper {
  /// Applique un cache de duration spécifiée à un provider
  /// Cache automatiquement invalidé après la durée
  static void applyCache({
    required Ref ref,
    required Duration duration,
    String? cacheKey,
  }) {
    final timer = Timer(duration, () {
      ref.invalidateSelf();
    });
    ref.onDispose(() => timer.cancel());
  }

  /// Applique un cache avec stockage local pour persistence
  /// Retourne les données en cache si disponible, sinon recharge
  static Future<bool> isDataCached({
    required String cacheKey,
    required Duration maxAge,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final lastRefresh = prefs.getInt('$cacheKey.timestamp');

    if (lastRefresh == null) return false;

    final now = DateTime.now().millisecondsSinceEpoch;
    final age = Duration(milliseconds: now - lastRefresh);

    return age < maxAge;
  }

  /// Sauvegarde un timestamp pour un cache key
  static Future<void> markCacheTime(String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      '$cacheKey.timestamp',
      DateTime.now().millisecondsSinceEpoch,
    );
  }

  /// Invalide complètement le cache pour une clé
  static Future<void> invalidateCache(String cacheKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('$cacheKey.timestamp');
  }
}

/// Provider pour gérer l'état du cache globalement
final cacheStateProvider = NotifierProvider<CacheStateNotifier, CacheState>(
  CacheStateNotifier.new,
);

class CacheState {
  final Set<String> invalidatedKeys;

  CacheState({this.invalidatedKeys = const {}});

  CacheState copyWith({Set<String>? invalidatedKeys}) {
    return CacheState(invalidatedKeys: invalidatedKeys ?? this.invalidatedKeys);
  }
}

class CacheStateNotifier extends Notifier<CacheState> {
  @override
  CacheState build() {
    return CacheState();
  }

  /// Invalide un cache spécifique et tous les related
  void invalidate(String pattern) {
    final updated = {...state.invalidatedKeys, pattern};
    state = state.copyWith(invalidatedKeys: updated);
  }

  /// Invalide tous les caches
  void invalidateAll() {
    state = state.copyWith(invalidatedKeys: {'*'});
  }

  /// Efface l'invalidation pour une clé (réactive le cache)
  void clearInvalidation(String pattern) {
    final updated = {...state.invalidatedKeys}..remove(pattern);
    state = state.copyWith(invalidatedKeys: updated);
  }
}

/// Extension utilitaire pour simplifier l'application de cache
extension CacheRefExtension on Ref {
  /// Applique automatiquement le cache et gère l'invalidation
  void cacheFor({required Duration duration, String? cacheKey}) {
    CacheHelper.applyCache(ref: this, duration: duration, cacheKey: cacheKey);
  }
}
