import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:path_provider/path_provider.dart';
import 'package:video_compress/video_compress.dart';

import '../constants/media_optimization.dart';
import '../../features/property/domain/entities/property.dart';

class OptimizedMedia {
  final Uint8List? bytes;
  final String? path;
  final String filename;

  const OptimizedMedia({required this.filename, this.bytes, this.path});
}

class MediaOptimizer {
  final MediaOptimizationConfig config;

  MediaOptimizer(this.config);

  Future<OptimizedMedia> optimize({
    required PlatformFile file,
    required MediaType type,
  }) async {
    if (kIsWeb) {
      if (file.bytes == null) {
        throw Exception('Web upload requires file bytes to be available.');
      }
      return OptimizedMedia(
        bytes: file.bytes as Uint8List,
        filename: file.name,
      );
    }
    if (type == MediaType.video) {
      return _optimizeVideo(file);
    }

    return _optimizePhoto(file);
  }

  Future<OptimizedMedia> _optimizePhoto(PlatformFile file) async {
    if (!config.enablePhotoCompression) {
      return _originalMedia(file);
    }

    final bytes = await _resolveBytes(file);
    if (bytes == null) {
      return _originalMedia(file);
    }

    var quality = config.initialPhotoQuality;
    Uint8List result = bytes;

    while (quality >= config.minPhotoQuality) {
      final compressed = await FlutterImageCompress.compressWithList(
        bytes,
        quality: quality,
        minWidth: config.maxPhotoDimension,
        minHeight: config.maxPhotoDimension,
        format: CompressFormat.webp,
      );

      result = Uint8List.fromList(compressed);
      if (result.lengthInBytes <= config.maxPhotoBytes) {
        break;
      }

      quality -= config.photoQualityStep;
    }

    if (result.lengthInBytes > config.maxPhotoBytes) {
      // Still too large; keep best effort but signal by throwing.
      throw Exception('Photo exceeds size limit after optimization.');
    }

    final filename = _replaceExtension(file.name, '.webp');
    return OptimizedMedia(bytes: result, filename: filename);
  }

  Future<OptimizedMedia> _optimizeVideo(PlatformFile file) async {
    if (!config.enableVideoCompression) {
      return _originalMedia(file);
    }

    if (file.path == null || file.path!.isEmpty) {
      return _originalMedia(file);
    }

    final medium = await VideoCompress.compressVideo(
      file.path!,
      quality: VideoQuality.MediumQuality,
      deleteOrigin: false,
      includeAudio: true,
    );

    final mediumFile = medium?.file;
    if (mediumFile == null) {
      return _originalMedia(file);
    }

    if (await mediumFile.length() <= config.maxVideoBytes) {
      return OptimizedMedia(path: mediumFile.path, filename: file.name);
    }

    final low = await VideoCompress.compressVideo(
      file.path!,
      quality: VideoQuality.LowQuality,
      deleteOrigin: false,
      includeAudio: true,
    );

    final lowFile = low?.file;
    if (lowFile != null && await lowFile.length() <= config.maxVideoBytes) {
      return OptimizedMedia(path: lowFile.path, filename: file.name);
    }

    throw Exception('Video exceeds size limit after optimization.');
  }

  Future<Uint8List?> _resolveBytes(PlatformFile file) async {
    if (file.bytes != null) {
      return file.bytes as Uint8List;
    }
    if (file.path == null || file.path!.isEmpty) {
      return null;
    }
    return File(file.path!).readAsBytes();
  }

  OptimizedMedia _originalMedia(PlatformFile file) {
    return OptimizedMedia(
      bytes: file.bytes,
      path: file.path,
      filename: file.name,
    );
  }

  String _replaceExtension(String name, String ext) {
    final dot = name.lastIndexOf('.');
    if (dot == -1) return '$name$ext';
    return '${name.substring(0, dot)}$ext';
  }

  static Future<void> clearVideoCache() async {
    await VideoCompress.deleteAllCache();
  }

  static Future<String> tempPath(String filename) async {
    final dir = await getTemporaryDirectory();
    return '${dir.path}/$filename';
  }
}
