class MediaOptimizationConfig {
  final int maxPhotoBytes;
  final int maxVideoBytes;
  final int maxPhotoDimension;
  final int initialPhotoQuality;
  final int minPhotoQuality;
  final int photoQualityStep;
  final bool enablePhotoCompression;
  final bool enableVideoCompression;

  const MediaOptimizationConfig({
    this.maxPhotoBytes = 2 * 1024 * 1024,
    this.maxVideoBytes = 10 * 1024 * 1024,
    this.maxPhotoDimension = 1920,
    this.initialPhotoQuality = 88,
    this.minPhotoQuality = 55,
    this.photoQualityStep = 7,
    this.enablePhotoCompression = true,
    this.enableVideoCompression = true,
  });

  MediaOptimizationConfig copyWith({
    int? maxPhotoBytes,
    int? maxVideoBytes,
    int? maxPhotoDimension,
    int? initialPhotoQuality,
    int? minPhotoQuality,
    int? photoQualityStep,
    bool? enablePhotoCompression,
    bool? enableVideoCompression,
  }) {
    return MediaOptimizationConfig(
      maxPhotoBytes: maxPhotoBytes ?? this.maxPhotoBytes,
      maxVideoBytes: maxVideoBytes ?? this.maxVideoBytes,
      maxPhotoDimension: maxPhotoDimension ?? this.maxPhotoDimension,
      initialPhotoQuality: initialPhotoQuality ?? this.initialPhotoQuality,
      minPhotoQuality: minPhotoQuality ?? this.minPhotoQuality,
      photoQualityStep: photoQualityStep ?? this.photoQualityStep,
      enablePhotoCompression:
          enablePhotoCompression ?? this.enablePhotoCompression,
      enableVideoCompression:
          enableVideoCompression ?? this.enableVideoCompression,
    );
  }
}
