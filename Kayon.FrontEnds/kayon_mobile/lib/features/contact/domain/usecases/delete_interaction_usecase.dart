import '../repositories/contact_repository.dart';

class DeleteInteractionUseCase {
  final ContactRepository repository;

  DeleteInteractionUseCase(this.repository);

  Future<void> call(String contactId, int interactionIndex) async {
    await repository.deleteInteraction(contactId, interactionIndex);
  }
}
