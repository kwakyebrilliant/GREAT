import 'dart:html' as html;

// Web-specific implementation
Future<void> launchUrlWeb(String url) async {
  html.window.open(url, '_blank');
}
