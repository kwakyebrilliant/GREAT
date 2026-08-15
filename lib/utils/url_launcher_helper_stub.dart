// Stub implementation for non-web platforms
Future<void> launchUrlWeb(String url) async {
  // This should never be called on non-web platforms
  throw UnsupportedError('launchUrlWeb is only supported on web');
}
