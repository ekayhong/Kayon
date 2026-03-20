import 'package:get_it/get_it.dart';
import '../services/dio_service.dart';
import '../constants/api_constants.dart';
import '../../features/login/data/repositories/auth_repository.dart';
import '../../features/user/data/repositories/user_repository.dart';
import '../../features/user/data/datasources/user_remote_datasource.dart';
import '../../features/login/domain/usecases/auth_usecases.dart';
import '../../features/donation/domain/repositories/billing_repository.dart';
import '../../features/donation/data/repositories/billing_repository_impl.dart';
import '../../features/notification/domain/repositories/notification_repository.dart';
import '../../features/notification/data/repositories/notification_repository_impl.dart';
import '../../features/notification/presentation/notifiers/notification_notifier.dart';
import '../../features/contact/data/datasources/contact_remote_datasource.dart';
import '../../features/contact/data/repositories/contact_repository_impl.dart';
import '../../features/contact/domain/repositories/contact_repository.dart';
import '../../features/property/data/datasources/property_remote_datasource.dart';
import '../../features/property/data/repositories/property_repository_impl.dart';
import '../../features/property/domain/repositories/property_repository.dart';

final GetIt getIt = GetIt.instance;

void setupServiceLocator() {
  // Core Services
  getIt.registerLazySingleton<DioService>(() => DioService());

  // Repositories
  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(dioService: getIt<DioService>()),
  );

  getIt.registerLazySingleton<UserRemoteDatasource>(
    () => UserRemoteDatasource(getIt<DioService>().client),
  );

  getIt.registerLazySingleton<UserRepository>(
    () => UserRepositoryImpl(getIt<UserRemoteDatasource>()),
  );

  getIt.registerLazySingleton<BillingRepository>(
    () => BillingRepositoryImpl(
      dio: getIt<DioService>().client,
      baseUrl: ApiConstants.billingBaseUrl,
    ),
  );

  getIt.registerLazySingleton<NotificationRepository>(
    () => NotificationRepositoryImpl(dio: getIt<DioService>().client),
  );

  getIt.registerLazySingleton<ContactRemoteDataSource>(
    () => ContactRemoteDataSource(getIt<DioService>().client),
  );

  getIt.registerLazySingleton<ContactRepository>(
    () => ContactRepositoryImpl(getIt<ContactRemoteDataSource>()),
  );

  getIt.registerLazySingleton<PropertyRemoteDatasource>(
    () => PropertyRemoteDatasource(getIt<DioService>().client),
  );

  getIt.registerLazySingleton<PropertyRepository>(
    () => PropertyRepositoryImpl(getIt<PropertyRemoteDatasource>()),
  );

  // Notifiers
  getIt.registerLazySingleton<NotificationNotifier>(
    () => NotificationNotifier(),
  );

  // Use Cases
  getIt.registerLazySingleton<LoginUseCase>(
    () => LoginUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<SignupUseCase>(
    () => SignupUseCase(getIt<AuthRepository>()),
  );

  getIt.registerLazySingleton<LogoutUseCase>(
    () => LogoutUseCase(getIt<AuthRepository>()),
  );
}
