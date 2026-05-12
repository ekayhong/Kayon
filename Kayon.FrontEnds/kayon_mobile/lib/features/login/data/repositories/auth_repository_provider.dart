import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';
import 'auth_repository.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final dio = getIt<DioService>();
  return AuthRepositoryImpl(dioService: dio);
});
