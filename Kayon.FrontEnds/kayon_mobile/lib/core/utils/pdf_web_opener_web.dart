// ignore_for_file: deprecated_member_use, avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<void> openPdfBytesOnWebImpl(List<int> bytes, String fileName) async {
  final blob = html.Blob([bytes], 'application/pdf');
  final blobUrl = html.Url.createObjectUrlFromBlob(blob);

  final anchor = html.AnchorElement(href: blobUrl)
    ..target = '_blank'
    ..download = fileName
    ..style.display = 'none';

  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();

  await Future<void>.delayed(const Duration(milliseconds: 300));
  html.Url.revokeObjectUrl(blobUrl);
}
