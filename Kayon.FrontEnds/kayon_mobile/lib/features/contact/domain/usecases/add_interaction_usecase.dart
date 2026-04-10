import '../entities/contact.dart';
import '../repositories/contact_repository.dart';

class AddInteractionUseCase {
  final ContactRepository repository;

  AddInteractionUseCase(this.repository);

  Future<void> call(String contactId, ContactInteraction interaction) async {
    await repository.addInteraction(contactId, interaction);
  }
}
