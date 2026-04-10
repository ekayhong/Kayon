/// Configuration centralisée des durées de cache par type de données
/// Permet d'ajuster finement les durées selon les patterns d'utilisation
abstract class CacheConfig {
  // Données qui changent rarement - Long cache
  static const Duration detailCacheDuration = Duration(minutes: 10);
  static const Duration agencyDetailCacheDuration = Duration(minutes: 10);
  static const Duration dashboardCacheDuration = Duration(minutes: 5);

  // Données qui changent modérément - Medium cache
  static const Duration listCacheDuration = Duration(minutes: 3);
  static const Duration agencyListCacheDuration = Duration(minutes: 5);

  // Données avec filtres fréquents - Short cache
  static const Duration filteredListCacheDuration = Duration(minutes: 1);
  static const Duration searchCacheDuration = Duration(minutes: 2);

  // Images - très long cache (presque permanent)
  static const Duration imageCacheDuration = Duration(hours: 24);

  // Statistiques - Court cache (souvent rafraîchies)
  static const Duration statsCacheDuration = Duration(minutes: 2);

  // Clés pour le stockage local
  static const String lastRefreshKey = 'last_refresh_';
  static const String cacheTimestampKey = 'cache_ts_';
}
