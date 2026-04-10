import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/features/transaction/domain/usecases/transaction_usecases.dart';

void main() {
  group('CreateDealFromContactUseCase', () {
    final useCase = CreateDealFromContactUseCase();
    final fixedNow = DateTime(2026, 4, 6, 10, 30);

    CreateDealFromContactRequest buildRequest({
      String currentUserId = 'user-1',
      String currentAgencyId = 'agency-1',
      DealPrimaryRole primaryRole = DealPrimaryRole.buyer,
      String selectedBienId = 'property-1',
      String selectedContactId = 'contact-1',
      Future<DealPropertyContext?> Function(String propertyId)? loadProperty,
      Future<DealContactContext?> Function(String contactId)? loadContact,
      String? officeNotarial,
      String? notaireId,
      DateTime? dateActePrevue,
      String? notes,
    }) {
      return CreateDealFromContactRequest(
        currentUserId: currentUserId,
        currentAgencyId: currentAgencyId,
        transactionType: 'Vente',
        statutPipeline: 'Prospect',
        primaryRole: primaryRole,
        probabiliteSucces: 65,
        prixCible: 250000,
        closingDays: 45,
        selectedBienId: selectedBienId,
        selectedContactId: selectedContactId,
        partageCoordonnees: true,
        notaireId: notaireId,
        officeNotarial: officeNotarial,
        dateActePrevue: dateActePrevue,
        notes: notes,
        now: fixedNow,
        loadPropertyContext:
            loadProperty ??
            (_) async => const DealPropertyContext(
              agencyId: 'agency-2',
              negotiatorUserId: 'negotiator-99',
            ),
        loadContactContext:
            loadContact ??
            (_) async => const DealContactContext(
              agencyId: 'agency-2',
              canBeBuyer: true,
              canBeTenant: false,
              canBeSellerOwner: false,
            ),
      );
    }

    test(
      'builds transaction and resolves agent/agency from property context',
      () async {
        final result = await useCase(buildRequest(notes: 'Note test'));

        expect(result.resolvedAgencyId, 'agency-2');
        expect(result.resolvedAgentPrincipalId, 'negotiator-99');
        expect(result.transaction.agentPrincipalId, 'negotiator-99');
        expect(result.transaction.agenceId, 'agency-2');
        expect(result.transaction.contacts.single.role, 'Acquereur');
        expect(result.transaction.dateCreation, fixedNow);
        expect(
          result.transaction.dateCloturePrevue,
          fixedNow.add(const Duration(days: 45)),
        );
        expect(result.transaction.notes, 'Note test');
      },
    );

    test(
      'falls back to contact agency when current/property agency are empty',
      () async {
        final result = await useCase(
          buildRequest(
            currentAgencyId: '',
            loadProperty: (_) async =>
                const DealPropertyContext(agencyId: '', negotiatorUserId: ''),
            loadContact: (_) async => const DealContactContext(
              agencyId: 'agency-contact',
              canBeBuyer: true,
              canBeTenant: false,
              canBeSellerOwner: false,
            ),
          ),
        );

        expect(result.resolvedAgencyId, 'agency-contact');
        expect(result.transaction.agenceId, 'agency-contact');
      },
    );

    test('throws on agency mismatch between property and contact', () async {
      expect(
        () => useCase(
          buildRequest(
            loadProperty: (_) async => const DealPropertyContext(
              agencyId: 'agency-a',
              negotiatorUserId: 'negotiator-a',
            ),
            loadContact: (_) async => const DealContactContext(
              agencyId: 'agency-b',
              canBeBuyer: true,
              canBeTenant: false,
              canBeSellerOwner: false,
            ),
          ),
        ),
        throwsA(
          predicate(
            (e) =>
                e is Exception &&
                e.toString().contains('pas dans la même agence'),
          ),
        ),
      );
    });

    test('throws on primary role mismatch', () async {
      expect(
        () => useCase(
          buildRequest(
            primaryRole: DealPrimaryRole.tenant,
            loadContact: (_) async => const DealContactContext(
              agencyId: 'agency-2',
              canBeBuyer: true,
              canBeTenant: false,
              canBeSellerOwner: false,
            ),
          ),
        ),
        throwsA(
          predicate(
            (e) =>
                e is Exception &&
                e.toString().contains('rôle principal sélectionné'),
          ),
        ),
      );
    });

    test('creates notary info only when data exists', () async {
      final withoutNotary = await useCase(buildRequest());
      expect(withoutNotary.transaction.notaire, isNull);

      final withNotary = await useCase(
        buildRequest(
          notaireId: 'notary-1',
          officeNotarial: 'Office ABC',
          dateActePrevue: DateTime(2026, 7, 15),
        ),
      );

      expect(withNotary.transaction.notaire, isNotNull);
      expect(withNotary.transaction.notaire!.contactId, 'notary-1');
      expect(withNotary.transaction.notaire!.officeNotarial, 'Office ABC');
      expect(
        withNotary.transaction.notaire!.dateActePrevue,
        DateTime(2026, 7, 15),
      );
    });
  });
}
