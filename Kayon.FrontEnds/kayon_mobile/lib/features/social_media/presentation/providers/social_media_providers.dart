import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/datasources/facebook_config_remote_datasource.dart';
import '../../data/datasources/social_media_mock_datasource.dart';
import '../../data/datasources/social_media_remote_datasource.dart';
import '../../data/repositories/facebook_config_repository_impl.dart';
import '../../data/repositories/social_media_repository_impl.dart';
import '../../domain/entities/social_entities.dart';
import '../../domain/repositories/facebook_config_repository.dart';
import '../../domain/repositories/social_media_repository.dart';
import '../../domain/usecases/facebook_config_usecases.dart';
import '../../domain/usecases/generate_ai_social_content_usecase.dart';
import '../../domain/usecases/get_multidiffusion_snapshot_usecase.dart';
import '../../domain/usecases/get_social_calendar_usecase.dart';
import '../../domain/usecases/move_social_post_usecase.dart';
import '../../domain/usecases/publish_social_plan_now_usecase.dart';
import '../../domain/usecases/schedule_social_plan_usecase.dart';

// ─── Social Media providers ───────────────────────────────────────────────────

final socialMediaDataSourceProvider = Provider<SocialMediaMockDataSource>(
  (_) => SocialMediaMockDataSource(),
);

final socialMediaRemoteDataSourceProvider =
    Provider<SocialMediaRemoteDataSource>(
      (_) => SocialMediaRemoteDataSource(),
    );

final socialPreferRemoteProvider = Provider<bool>((_) => true);

final socialMediaRepositoryProvider = Provider<SocialMediaRepository>((ref) {
  return SocialMediaRepositoryImpl(
    remoteDataSource: ref.watch(socialMediaRemoteDataSourceProvider),
    mockDataSource: ref.watch(socialMediaDataSourceProvider),
    preferRemote: ref.watch(socialPreferRemoteProvider),
  );
});

final getMultidiffusionSnapshotUseCaseProvider =
    Provider<GetMultidiffusionSnapshotUseCase>((ref) =>
        GetMultidiffusionSnapshotUseCase(
            ref.watch(socialMediaRepositoryProvider)));

final generateAiSocialContentUseCaseProvider =
    Provider<GenerateAiSocialContentUseCase>((ref) =>
        GenerateAiSocialContentUseCase(
            ref.watch(socialMediaRepositoryProvider)));

final scheduleSocialPlanUseCaseProvider =
    Provider<ScheduleSocialPlanUseCase>((ref) =>
        ScheduleSocialPlanUseCase(ref.watch(socialMediaRepositoryProvider)));

final publishSocialPlanNowUseCaseProvider =
    Provider<PublishSocialPlanNowUseCase>((ref) =>
        PublishSocialPlanNowUseCase(ref.watch(socialMediaRepositoryProvider)));

final getSocialCalendarUseCaseProvider =
    Provider<GetSocialCalendarUseCase>((ref) =>
        GetSocialCalendarUseCase(ref.watch(socialMediaRepositoryProvider)));

final moveSocialPostUseCaseProvider = Provider<MoveSocialPostUseCase>((ref) =>
    MoveSocialPostUseCase(ref.watch(socialMediaRepositoryProvider)));

final multidiffusionSnapshotProvider = FutureProvider.autoDispose
    .family<MultidiffusionSnapshot, String>((ref, propertyId) async {
  final useCase = ref.watch(getMultidiffusionSnapshotUseCaseProvider);
  return useCase(propertyId);
});

class SocialEditorDraftNotifier extends Notifier<SocialEditorDraft?> {
  SocialEditorDraftNotifier(this._propertyId);

  final String _propertyId;

  @override
  SocialEditorDraft? build() {
    _loadDraft(SocialPostType.post);
    return null;
  }

  Future<void> _loadDraft(SocialPostType type) async {
    final useCase = ref.read(generateAiSocialContentUseCaseProvider);
    state = await useCase(_propertyId, type);
  }

  Future<void> regenerate(SocialPostType type) => _loadDraft(type);

  void updateText(String text) {
    final draft = state;
    if (draft == null) return;
    state = draft.copyWith(text: text);
  }

  void toggleHashtag(String hashtag) {
    final draft = state;
    if (draft == null) return;
    final next = <String>[...draft.hashtags];
    if (next.contains(hashtag)) {
      next.remove(hashtag);
    } else {
      next.add(hashtag);
    }
    state = draft.copyWith(hashtags: next);
  }
}

final socialEditorDraftProvider = NotifierProvider.family<
    SocialEditorDraftNotifier, SocialEditorDraft?, String>(
  SocialEditorDraftNotifier.new,
);

class SocialCalendarNotifier extends Notifier<List<SocialCalendarItem>> {
  @override
  List<SocialCalendarItem> build() {
    _load();
    return const [];
  }

  Future<void> _load() async {
    final useCase = ref.read(getSocialCalendarUseCaseProvider);
    final now = DateTime.now();
    state = await useCase(
      now.subtract(const Duration(days: 1)),
      now.add(const Duration(days: 7)),
    );
  }

  Future<void> moveItem(
      String id, DateTime newDate, SocialPlatform platform) async {
    final useCase = ref.read(moveSocialPostUseCaseProvider);
    await useCase(id, newDate, platform);
    state = [
      for (final item in state)
        if (item.id == id) item.copyWith(startAt: newDate, platform: platform)
        else item,
    ];
  }
}

final socialCalendarProvider =
    NotifierProvider<SocialCalendarNotifier, List<SocialCalendarItem>>(
  SocialCalendarNotifier.new,
);

// ─── Facebook Config providers ────────────────────────────────────────────────

final facebookConfigDataSourceProvider =
    Provider<FacebookConfigRemoteDataSource>(
        (_) => FacebookConfigRemoteDataSource());

final facebookConfigRepositoryProvider = Provider<FacebookConfigRepository>(
  (ref) => FacebookConfigRepositoryImpl(
      ref.watch(facebookConfigDataSourceProvider)),
);

final getFacebookConfigUseCaseProvider =
    Provider<GetFacebookConfigUseCase>((ref) =>
        GetFacebookConfigUseCase(ref.watch(facebookConfigRepositoryProvider)));

final getFacebookOAuthUrlUseCaseProvider =
    Provider<GetFacebookOAuthUrlUseCase>((ref) =>
        GetFacebookOAuthUrlUseCase(ref.watch(facebookConfigRepositoryProvider)));

final exchangeFacebookOAuthCodeUseCaseProvider =
    Provider<ExchangeFacebookOAuthCodeUseCase>((ref) =>
        ExchangeFacebookOAuthCodeUseCase(
            ref.watch(facebookConfigRepositoryProvider)));

final saveFacebookConfigUseCaseProvider =
    Provider<SaveFacebookConfigUseCase>((ref) =>
        SaveFacebookConfigUseCase(ref.watch(facebookConfigRepositoryProvider)));

final checkFacebookPermissionsUseCaseProvider =
    Provider<CheckFacebookPermissionsUseCase>((ref) =>
        CheckFacebookPermissionsUseCase(
            ref.watch(facebookConfigRepositoryProvider)));

final testFacebookPublishUseCaseProvider =
    Provider<TestFacebookPublishUseCase>((ref) => TestFacebookPublishUseCase(
        ref.watch(facebookConfigRepositoryProvider)));

final deleteFacebookConfigUseCaseProvider =
    Provider<DeleteFacebookConfigUseCase>((ref) => DeleteFacebookConfigUseCase(
        ref.watch(facebookConfigRepositoryProvider)));

final facebookConfigProvider = FutureProvider.autoDispose
    .family<FacebookConfig, String>((ref, agencyId) async {
  final useCase = ref.watch(getFacebookConfigUseCaseProvider);
  return useCase(agencyId);
});

final facebookPermissionsProvider = FutureProvider.autoDispose
    .family<FacebookPermissions, String>((ref, agencyId) async {
  final useCase = ref.watch(checkFacebookPermissionsUseCaseProvider);
  return useCase(agencyId);
});
