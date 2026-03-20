import 'dart:io';

import 'package:dio/dio.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:http_parser/http_parser.dart' as http_parser;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/media_optimization.dart';
import '../../../../core/services/media_optimizer.dart';
import '../../domain/entities/property.dart';
import '../models/property_model.dart';

class MediaRemoteDatasource {
  final Dio dio;
  final MediaOptimizer optimizer;

  MediaRemoteDatasource(this.dio, {MediaOptimizationConfig? config})
    : optimizer = MediaOptimizer(config ?? const MediaOptimizationConfig());

  /// Liste les photos d'une propriété
  Future<List<PropertyMediaModel>> listMedia(String propertyId) async {
    try {
      final response = await dio.get(
        '${ApiConstants.propertiesEndpoint}/$propertyId/media',
      );

      if (response.statusCode == 200) {
        final data = response.data;
        if (data is List) {
          return data.map((m) => PropertyMediaModel.fromJson(m)).toList();
        }
        return [];
      }

      throw Exception('Failed to list media: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error listing media: $e');
    }
  }

  /// Upload une seule photo
  Future<PropertyMediaModel> uploadMedia({
    required String propertyId,
    required PlatformFile file,
    required MediaType type,
    String? description,
  }) async {
    try {
      final optimized = await optimizer.optimize(file: file, type: type);

      final response = await _postMediaWithFallback(
        propertyId: propertyId,
        optimizedMedias: [optimized],
        onSendProgress: null,
      );

      if (response.statusCode == 201 || response.statusCode == 200) {
        final responseData = response.data;
        if (responseData['medias'] != null &&
            responseData['medias'].isNotEmpty) {
          return PropertyMediaModel.fromJson(responseData['medias'][0]);
        }
        throw Exception('No media returned from upload');
      }

      throw Exception('Failed to upload media: ${response.statusCode}');
    } catch (e) {
      throw Exception('Error uploading media: $e');
    }
  }

  /// Upload multiple photos en une seule requête (optimisé)
  Future<List<PropertyMediaModel>> uploadMultipleMedia({
    required String propertyId,
    required List<File> files,
    void Function(int current, int total)? onProgress,
  }) async {
    final platformFiles = <PlatformFile>[];
    for (final file in files) {
      platformFiles.add(
        PlatformFile(
          name: file.path.split('/').last,
          size: await file.length(),
          path: file.path,
        ),
      );
    }

    return uploadMultiplePlatformMedia(
      propertyId: propertyId,
      files: platformFiles,
      onProgress: onProgress,
    );
  }

  /// Upload multiple photos en une seule requête (optimisé)
  Future<List<PropertyMediaModel>> uploadMultiplePlatformMedia({
    required String propertyId,
    required List<PlatformFile> files,
    void Function(int current, int total)? onProgress,
  }) async {
    try {
      final optimizedMedias = <OptimizedMedia>[];

      // Optimiser et préparer tous les fichiers
      for (int i = 0; i < files.length; i++) {
        final platformFile = files[i];
        onProgress?.call(i + 1, files.length);

        final optimized = await optimizer.optimize(
          file: platformFile,
          type: MediaType.photo,
        );

        optimizedMedias.add(optimized);
      }

      // Upload unitaire par photo pour garantir qu'aucun fichier ne soit ignoré.
      // Certains backends/gateways ne traitent qu'une partie du batch multipart.
      final uploaded = <PropertyMediaModel>[];
      for (int i = 0; i < optimizedMedias.length; i++) {
        final response = await _postMediaWithFallback(
          propertyId: propertyId,
          optimizedMedias: [optimizedMedias[i]],
          onSendProgress: null,
        );

        if (response.statusCode != 200 && response.statusCode != 201) {
          throw Exception('Failed to upload media: ${response.statusCode}');
        }

        final data = response.data;
        if (data is Map &&
            data['medias'] is List &&
            (data['medias'] as List).isNotEmpty) {
          final created = (data['medias'] as List)
              .map((m) => PropertyMediaModel.fromJson(m))
              .toList();
          uploaded.addAll(created);
        }

        onProgress?.call(i + 1, optimizedMedias.length);
      }

      return uploaded;
    } on DioException catch (e) {
      final backendMessage = e.response?.data;
      throw Exception(
        'Error uploading multiple media: ${e.message} '
        '(status: ${e.response?.statusCode}, data: $backendMessage)',
      );
    } catch (e) {
      throw Exception('Error uploading multiple media: $e');
    }
  }

  /// Supprime une photo
  Future<void> deleteMedia({
    required String propertyId,
    required String mediaId,
  }) async {
    try {
      final response = await dio.delete(
        '${ApiConstants.propertiesEndpoint}/$propertyId/media/$mediaId',
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to delete media: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting media: $e');
    }
  }

  /// Réorganise les photos
  Future<void> reorderMedia({
    required String propertyId,
    required List<String> mediaIds,
  }) async {
    try {
      final response = await dio.put(
        '${ApiConstants.propertiesEndpoint}/$propertyId/media/reorder',
        data: mediaIds,
      );

      if (response.statusCode != 204 && response.statusCode != 200) {
        throw Exception('Failed to reorder media: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error reordering media: $e');
    }
  }

  Future<Response<dynamic>> _postMediaWithFallback({
    required String propertyId,
    required List<OptimizedMedia> optimizedMedias,
    ProgressCallback? onSendProgress,
  }) async {
    final nestedUrl = '${ApiConstants.propertiesEndpoint}/$propertyId/media';

    try {
      // Route REST imbriquée: MediaController attend [FromForm] List<IFormFile> files
      final formData = await _createFormData(
        propertyId,
        optimizedMedias,
        fileFieldName: 'files',
      );

      return await dio.post(
        nestedUrl,
        data: formData,
        options: Options(
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: onSendProgress,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode != 404) rethrow;

      // Fallback: créer un NOUVEAU FormData avec MultipartFiles FRAIS
      // (ne pas réutiliser le FormData du premier POST)
      final formData = await _createFormData(
        propertyId,
        optimizedMedias,
        fileFieldName: 'file',
      );

      final legacyUrl = '${ApiConstants.mediaEndpoint}?propertyId=$propertyId';
      debugPrint('Nested media route 404, fallback to: $legacyUrl');

      return dio.post(
        legacyUrl,
        data: formData,
        options: Options(
          sendTimeout: const Duration(minutes: 5),
          receiveTimeout: const Duration(minutes: 5),
        ),
        onSendProgress: onSendProgress,
      );
    }
  }

  /// Crée un FormData frais avec MultipartFiles pour les optimizedMedias
  Future<FormData> _createFormData(
    String propertyId,
    List<OptimizedMedia> optimizedMedias, {
    required String fileFieldName,
  }) async {
    final formData = FormData();
    // Backend ASP.NET attend propertyId dans le FormData
    formData.fields.add(MapEntry('propertyId', propertyId));
    // Garde un contrat explicite avec le backend ASP.NET (type est optionnel).
    formData.fields.add(const MapEntry('type', 'photo'));

    for (final optimized in optimizedMedias) {
      // Pour bytes: créer une COPIE indépendante à chaque fois
      if (optimized.bytes != null) {
        final bytesCopy = Uint8List.fromList(optimized.bytes!);
        final multipartFile = MultipartFile.fromBytes(
          bytesCopy,
          filename: optimized.filename,
          contentType: _contentTypeFromFilename(optimized.filename),
        );
        formData.files.add(MapEntry(fileFieldName, multipartFile));
      } else if (optimized.path != null && optimized.path!.isNotEmpty) {
        // Pour fichiers: créer un nouveau MultipartFile.fromFile à chaque fois
        final multipartFile = await MultipartFile.fromFile(
          optimized.path!,
          filename: optimized.filename,
          contentType: _contentTypeFromFilename(optimized.filename),
        );
        formData.files.add(MapEntry(fileFieldName, multipartFile));
      } else {
        throw Exception('OptimizedMedia doit avoir bytes ou path');
      }
    }

    return formData;
  }

  http_parser.MediaType _contentTypeFromFilename(String filename) {
    final lower = filename.toLowerCase();

    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return http_parser.MediaType('image', 'jpeg');
    }
    if (lower.endsWith('.png')) {
      return http_parser.MediaType('image', 'png');
    }
    if (lower.endsWith('.webp')) {
      return http_parser.MediaType('image', 'webp');
    }
    if (lower.endsWith('.gif')) {
      return http_parser.MediaType('image', 'gif');
    }
    if (lower.endsWith('.mp4')) {
      return http_parser.MediaType('video', 'mp4');
    }
    if (lower.endsWith('.mov')) {
      return http_parser.MediaType('video', 'quicktime');
    }
    if (lower.endsWith('.avi')) {
      return http_parser.MediaType('video', 'x-msvideo');
    }

    return http_parser.MediaType('application', 'octet-stream');
  }
}
