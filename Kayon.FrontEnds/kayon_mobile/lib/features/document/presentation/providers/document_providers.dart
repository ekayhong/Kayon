import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/document_template.dart';
import '../../domain/usecases/get_document_templates_usecase.dart';
import '../../domain/usecases/get_document_template_usecase.dart';
import '../../domain/usecases/delete_document_template_usecase.dart';
import '../../domain/usecases/upload_document_template_usecase.dart';
import '../../domain/usecases/update_document_template_usecase.dart';
import '../../domain/usecases/update_template_html_content_usecase.dart';
import '../../domain/usecases/generate_document_usecase.dart';
import '../../data/repositories/document_template_repository_impl.dart';
import '../../data/repositories/document_generation_repository_impl.dart';
import '../../data/datasources/document_template_remote_datasource.dart';
import '../../data/datasources/document_generation_remote_datasource.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/di/service_locator.dart';

// Repository providers
final documentTemplateRepositoryProvider = Provider((ref) {
  final dioService = getIt<DioService>();
  final datasource = DocumentTemplateRemoteDatasource(dioService);
  return DocumentTemplateRepositoryImpl(datasource);
});

final documentGenerationRepositoryProvider = Provider((ref) {
  final dioService = getIt<DioService>();
  final datasource = DocumentGenerationRemoteDatasource(dioService);
  return DocumentGenerationRepositoryImpl(datasource);
});

// UseCase providers
final getDocumentTemplatesUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return GetDocumentTemplatesUseCase(repository);
});

final getDocumentTemplateUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return GetDocumentTemplateUseCase(repository);
});

final deleteDocumentTemplateUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return DeleteDocumentTemplateUseCase(repository);
});

final uploadDocumentTemplateUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return UploadDocumentTemplateUseCase(repository);
});

final updateDocumentTemplateUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return UpdateDocumentTemplateUseCase(repository);
});

final updateTemplateHtmlContentUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentTemplateRepositoryProvider);
  return UpdateTemplateHtmlContentUseCase(repository);
});

final generateDocumentUseCaseProvider = Provider((ref) {
  final repository = ref.watch(documentGenerationRepositoryProvider);
  return GenerateDocumentUseCase(repository);
});

// Data providers
final documentTemplatesProvider = FutureProvider<List<DocumentTemplate>>((
  ref,
) async {
  final usecase = ref.watch(getDocumentTemplatesUseCaseProvider);
  return await usecase();
});

final documentTemplateDetailProvider =
    FutureProvider.family<DocumentTemplate?, String>((ref, templateId) async {
      final usecase = ref.watch(getDocumentTemplateUseCaseProvider);
      return await usecase(templateId);
    });

// Category filter provider
final selectedCategoryProvider =
    NotifierProvider<SelectedCategoryNotifier, DocumentTemplateCategory?>(
      SelectedCategoryNotifier.new,
    );

class SelectedCategoryNotifier extends Notifier<DocumentTemplateCategory?> {
  @override
  DocumentTemplateCategory? build() => null;

  void setCategory(DocumentTemplateCategory? category) {
    state = category;
  }
}

// Filtered templates by category
final filteredDocumentTemplatesProvider =
    Provider<AsyncValue<List<DocumentTemplate>>>((ref) {
      final templatesAsync = ref.watch(documentTemplatesProvider);
      final selectedCategory = ref.watch(selectedCategoryProvider);

      return templatesAsync.whenData((templates) {
        if (selectedCategory == null) {
          return templates;
        }
        return templates.where((t) => t.category == selectedCategory).toList();
      });
    });

// Selected template ID for QuickPreview
final selectedTemplateIdProvider =
    NotifierProvider<SelectedTemplateIdNotifier, String?>(
      SelectedTemplateIdNotifier.new,
    );

class SelectedTemplateIdNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void setTemplateId(String? id) {
    state = id;
  }
}

// Selection provider for bulk actions
final documentSelectionProvider =
    NotifierProvider<DocumentSelectionNotifier, Set<String>>(
      DocumentSelectionNotifier.new,
    );

class DocumentSelectionNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => {};

  void toggleSelection(String templateId) {
    if (state.contains(templateId)) {
      state = {...state}..remove(templateId);
    } else {
      state = {...state, templateId};
    }
  }

  void selectAll(List<String> templateIds) {
    state = Set.from(templateIds);
  }

  void clearSelection() {
    state = {};
  }
}
