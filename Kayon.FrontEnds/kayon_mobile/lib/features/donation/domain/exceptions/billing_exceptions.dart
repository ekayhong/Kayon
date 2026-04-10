class BillingEndpointUnavailableException implements Exception {
  final String path;
  final List<String> attemptedUrls;

  BillingEndpointUnavailableException({
    required this.path,
    required this.attemptedUrls,
  });

  @override
  String toString() {
    return 'BillingEndpointUnavailableException(path: $path, attemptedUrls: $attemptedUrls)';
  }
}
