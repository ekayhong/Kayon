import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';
import 'package:url_launcher/url_launcher.dart';
import 'pdf_web_opener.dart';

class PdfHelper {
  static Future<String> downloadPdfToTemp(String url, String fileName) async {
    final safeName = _ensurePdfExtension(_sanitizeFileName(fileName));
    final tempDir = await getTemporaryDirectory();
    final filePath = '${tempDir.path}/$safeName';

    if (!File(filePath).existsSync()) {
      final dio = Dio();
      await dio.download(url, filePath);
    }

    return filePath;
  }

  static Future<void> downloadAndOpenPdf(
    String url,
    String fileName, {
    Map<String, dynamic>? headers,
    Dio? dioClient,
  }) async {
    try {
      final dio = dioClient ?? Dio();

      if (kIsWeb) {
        final safeName = _ensurePdfExtension(_sanitizeFileName(fileName));
        final response = await dio.get(
          url,
          options: Options(responseType: ResponseType.bytes, headers: headers),
        );

        final bytes = response.data is List<int>
            ? response.data as List<int>
            : List<int>.from(response.data as List<dynamic>);

        await openPdfBytesOnWeb(bytes, safeName);
        return;
      }

      final safeName = _ensurePdfExtension(_sanitizeFileName(fileName));
      final tempDir = await getTemporaryDirectory();
      final filePath = '${tempDir.path}/$safeName';

      await dio.download(url, filePath, options: Options(headers: headers));

      final result = await OpenFile.open(filePath);
      if (result.type != ResultType.done) {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } else {
          throw Exception('Impossible d\'ouvrir le document');
        }
      }
    } catch (e) {
      rethrow;
    }
  }

  static String _sanitizeFileName(String fileName) {
    final cleaned = fileName.trim().replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    return cleaned.isEmpty ? 'document.pdf' : cleaned;
  }

  static String _ensurePdfExtension(String fileName) {
    return fileName.toLowerCase().endsWith('.pdf') ? fileName : '$fileName.pdf';
  }
}
