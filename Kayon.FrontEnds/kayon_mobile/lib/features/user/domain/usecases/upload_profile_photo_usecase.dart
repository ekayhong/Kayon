/// Upload profile photo use case
library;

import '../../data/repositories/user_repository.dart';

class UploadProfilePhotoUseCase {
  final UserRepository repository;

  UploadProfilePhotoUseCase(this.repository);

  Future<String> call({
    required String userId,
    required List<int> bytes,
    required String filename,
    String? mimeType,
  }) {
    return repository.uploadProfilePhoto(
      userId: userId,
      bytes: bytes,
      filename: filename,
      mimeType: mimeType,
    );
  }
}
