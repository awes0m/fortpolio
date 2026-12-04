import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:html/parser.dart' as html_parser;

class UrlMetadata {
  final String title;
  final String description;
  final String? imageUrl;
  final String domain;
  final String originalUrl;

  UrlMetadata({
    required this.title,
    required this.description,
    this.imageUrl,
    required this.domain,
    required this.originalUrl,
  });
}

class UrlMetadataService {
  Future<UrlMetadata> fetchMetadata(String rawUrl) async {
    String url = rawUrl.trim();
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'https://$url';
    }

    final uri = Uri.tryParse(url);
    if (uri == null || !uri.hasAuthority) {
      throw Exception('Invalid URL format');
    }

    final domain = uri.host.replaceFirst(RegExp(r'^www\.'), '');

    try {
      final response = await http.get(
        uri,
        headers: {
          'User-Agent':
              'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36',
          'Accept': 'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
        },
      ).timeout(const Duration(seconds: 8));

      if (response.statusCode >= 200 && response.statusCode < 300) {
        final document = html_parser.parse(utf8.decode(response.bodyBytes, allowMalformed: true));

        // 1. Title
        String? title;
        final ogTitle = document.querySelector('meta[property="og:title"]')?.attributes['content'];
        final twitterTitle = document.querySelector('meta[name="twitter:title"]')?.attributes['content'];
        final tagTitle = document.querySelector('title')?.text;
        title = ogTitle ?? twitterTitle ?? tagTitle;

        // 2. Description
        String? description;
        final ogDesc = document.querySelector('meta[property="og:description"]')?.attributes['content'];
        final twitterDesc = document.querySelector('meta[name="twitter:description"]')?.attributes['content'];
        final metaDesc = document.querySelector('meta[name="description"]')?.attributes['content'];
        description = ogDesc ?? twitterDesc ?? metaDesc;

        // 3. Image
        String? imageUrl;
        final ogImage = document.querySelector('meta[property="og:image"]')?.attributes['content'];
        final twitterImage = document.querySelector('meta[name="twitter:image"]')?.attributes['content'];
        imageUrl = ogImage ?? twitterImage;

        // Clean relative image URLs
        if (imageUrl != null && imageUrl.isNotEmpty && !imageUrl.startsWith('http')) {
          imageUrl = uri.resolve(imageUrl).toString();
        }

        return UrlMetadata(
          title: (title != null && title.trim().isNotEmpty) ? title.trim() : 'Advisory from $domain',
          description: (description != null && description.trim().isNotEmpty)
              ? description.trim()
              : 'External cybersecurity report and analysis published on $domain.',
          imageUrl: (imageUrl != null && imageUrl.trim().isNotEmpty) ? imageUrl.trim() : null,
          domain: domain,
          originalUrl: url,
        );
      }
    } catch (_) {
      // Fallback if scraping is blocked by CORS or network timeout
    }

    // Graceful fallback: construct from domain and URL path
    final pathSegments = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    final slugTitle = pathSegments.isNotEmpty
        ? pathSegments.last.replaceAll(RegExp(r'[-_]'), ' ').replaceFirst(RegExp(r'\.[a-zA-Z0-9]+$'), '')
        : 'Cybersecurity Advisory from $domain';

    final capitalizedTitle = slugTitle.isNotEmpty
        ? '${slugTitle[0].toUpperCase()}${slugTitle.substring(1)}'
        : 'Cybersecurity Intelligence from $domain';

    return UrlMetadata(
      title: capitalizedTitle,
      description: 'External security research, threat indicator, or CVE disclosure hosted at $domain.',
      imageUrl: null,
      domain: domain,
      originalUrl: url,
    );
  }
}
