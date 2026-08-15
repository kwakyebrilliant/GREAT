import 'dart:convert';
import 'package:http/http.dart' as http;

class DoiMetricsService {
  // Fetch citation count from Crossref API
  Future<int> getCitationCount(String doi) async {
    try {
      // Clean DOI - remove 'https://doi.org/' prefix if present
      String cleanDoi = doi
          .replaceAll('https://doi.org/', '')
          .replaceAll('http://doi.org/', '');

      final url = Uri.parse('https://api.crossref.org/works/$cleanDoi');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final message = data['message'];

        // Crossref provides 'is-referenced-by-count' for citations
        if (message != null && message['is-referenced-by-count'] != null) {
          return message['is-referenced-by-count'] as int;
        }
      }

      return 0;
    } catch (e) {
      // If API fails, return 0
      return 0;
    }
  }

  // Fetch download count from DataCite API
  Future<int> getDownloadCount(String doi) async {
    try {
      // Clean DOI - remove 'https://doi.org/' prefix if present
      String cleanDoi = doi
          .replaceAll('https://doi.org/', '')
          .replaceAll('http://doi.org/', '');

      final url = Uri.parse('https://api.datacite.org/dois/$cleanDoi');
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final attributes = data['data']?['attributes'];

        // DataCite provides download count in attributes
        if (attributes != null && attributes['downloadCount'] != null) {
          return attributes['downloadCount'] as int;
        }

        // Alternative: check for view count or usage stats
        if (attributes != null && attributes['viewCount'] != null) {
          return attributes['viewCount'] as int;
        }
      }

      return 0;
    } catch (e) {
      // If API fails, return 0
      return 0;
    }
  }

  // Fetch both citation and download counts
  Future<Map<String, int>> getMetrics(String doi) async {
    try {
      final citationCount = await getCitationCount(doi);
      final downloadCount = await getDownloadCount(doi);

      return {
        'citations': citationCount,
        'downloads': downloadCount,
      };
    } catch (e) {
      return {
        'citations': 0,
        'downloads': 0,
      };
    }
  }
}
