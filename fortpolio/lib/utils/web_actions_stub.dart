import 'dart:typed_data';

/// Non-web fallback stubs so tests and non-web builds compile cleanly.
void openInNewTab(String url) {}

void downloadFromUrl({required String url, String? suggestedFileName}) {}

void downloadBytes({
  required Uint8List bytes,
  required String fileName,
  String mimeType = 'image/png',
}) {}
