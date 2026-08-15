import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart' as url_launcher;

// Conditional import for web
import 'url_launcher_helper_stub.dart'
    if (dart.library.html) 'url_launcher_helper_web.dart' as platform;

/// Helper class to launch URLs in a platform-agnostic way
class UrlLauncherHelper {
  /// Launches a URL in the default browser
  static Future<void> launchUrl(String url) async {
    // Ensure URL has a scheme
    final urlWithScheme = url.startsWith('http://') || url.startsWith('https://')
        ? url
        : 'https://$url';

    if (kIsWeb) {
      // Use platform-specific implementation for web
      await platform.launchUrlWeb(urlWithScheme);
    } else {
      // Use url_launcher for mobile
      final uri = Uri.parse(urlWithScheme);
      if (await url_launcher.canLaunchUrl(uri)) {
        await url_launcher.launchUrl(uri, mode: url_launcher.LaunchMode.externalApplication);
      } else {
        throw Exception('Could not launch $urlWithScheme');
      }
    }
  }
}
