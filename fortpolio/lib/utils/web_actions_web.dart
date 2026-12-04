// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:html' as html;
import 'dart:typed_data';

/// Open external links in a new browser tab (for app-type items).
void openInNewTab(String url) {
  html.window.open(url, '_blank');
}

/// Download an image using AnchorElement download attribute.
void downloadFromUrl({required String url, String? suggestedFileName}) {
  final anchor = html.AnchorElement(href: url)
    ..download = suggestedFileName ?? url.split('/').last
    ..target = '_blank';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
}

/// Download raw [bytes] as a file in the browser via a Blob object URL.
void downloadBytes({
  required Uint8List bytes,
  required String fileName,
  String mimeType = 'image/png',
}) {
  final blob = html.Blob([bytes], mimeType);
  final objectUrl = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: objectUrl)..download = fileName;
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(objectUrl);
}
