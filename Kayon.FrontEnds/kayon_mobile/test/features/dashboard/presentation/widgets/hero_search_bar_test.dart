import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/core/layout/app_shell_scope.dart';
import 'package:kayon_mobile/features/contact/presentation/providers/contact_providers.dart';
import 'package:kayon_mobile/features/dashboard/presentation/widgets/hero_search_bar.dart';
import 'package:kayon_mobile/features/property/domain/entities/property_list_item.dart';
import 'package:kayon_mobile/features/property/presentation/providers/property_providers.dart';
import 'package:kayon_mobile/features/contact/domain/entities/contact.dart';
import 'package:kayon_mobile/features/transaction/domain/entities/transaction.dart';
import 'package:kayon_mobile/features/transaction/presentation/providers/transaction_providers.dart';

Contact _seedContact({
  required String id,
  required String firstName,
  required String lastName,
  required String email,
}) {
  final now = DateTime(2026, 1, 1);
  return Contact(
    id: id,
    agencyId: 'a1',
    roles: const [ContactRole.buyer],
    relationStatus: RelationStatus.prospect,
    firstName: firstName,
    lastName: lastName,
    email: email,
    createdAt: now,
    updatedAt: now,
  );
}

Transaction _seedTransaction({required String id, required String reference}) {
  final now = DateTime(2026, 1, 1);
  return Transaction(
    id: id,
    reference: reference,
    type: 'Vente',
    statutPipeline: 'Ouvert',
    agenceId: 'a1',
    agentPrincipalId: 'u1',
    probabiliteSucces: 50,
    dateCreation: now,
    biensPrincipaux: const [],
    contacts: const [],
    financieres: Financieres(
      prixVenteHT: 100000,
      prixVenteTTC: 100000,
      commissionsAgence: 5000,
    ),
    valeurPipeline: 100000,
    santeDeal: 'Bon',
    createdAt: now,
    updatedAt: now,
  );
}

Future<void> _pumpSearchBar(
  WidgetTester tester, {
  required AppShellController controller,
  required List<PropertyListItem> properties,
  required List<Contact> contacts,
  required List<Transaction> transactions,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        allPropertiesProvider.overrideWith((ref) async {
          return {'properties': properties, 'totalCount': properties.length};
        }),
        contactsProvider.overrideWith((ref) async {
          return {'contacts': contacts, 'totalCount': contacts.length};
        }),
        transactionsProvider.overrideWith((ref, status) async {
          return transactions;
        }),
      ],
      child: MaterialApp(
        home: MediaQuery(
          data: const MediaQueryData(size: Size(1200, 800)),
          child: AppShellScope(
            controller: controller,
            child: const Scaffold(body: HeroSearchBar()),
          ),
        ),
      ),
    ),
  );
}

Future<void> _enterSearchQuery(WidgetTester tester, String query) async {
  await tester.enterText(find.byType(TextField).first, query);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'HeroSearchBar navigates to properties tab when tapping see-all properties',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededProperty = PropertyListItem(
        id: 'p1',
        title: 'Appartement Paris',
        city: 'Paris',
        price: 350000,
        transactionType: 'sale',
      );

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[seededProperty],
        contacts: <Contact>[],
        transactions: <Transaction>[],
      );

      await _enterSearchQuery(tester, 'paris');

      final seeAllProperties = find.byKey(
        const Key('hero-search-see-all-properties'),
      );
      expect(seeAllProperties, findsOneWidget);

      await tester.tap(seeAllProperties);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 1);
    },
  );

  testWidgets(
    'HeroSearchBar navigates to properties tab when tapping a property suggestion',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededProperty = PropertyListItem(
        id: 'p1',
        title: 'Appartement Paris',
        city: 'Paris',
        price: 350000,
        transactionType: 'sale',
      );

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[seededProperty],
        contacts: <Contact>[],
        transactions: <Transaction>[],
      );

      await _enterSearchQuery(tester, 'paris');

      final propertySuggestion = find.text('Appartement Paris');
      expect(propertySuggestion, findsOneWidget);

      await tester.tap(propertySuggestion);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 1);
    },
  );

  testWidgets(
    'HeroSearchBar navigates to contacts tab when tapping see-all contacts',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededContact = _seedContact(
        id: 'c1',
        firstName: 'Marie',
        lastName: 'Durand',
        email: 'marie@example.com',
      );

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[],
        contacts: <Contact>[seededContact],
        transactions: <Transaction>[],
      );

      await _enterSearchQuery(tester, 'marie');

      final seeAllContacts = find.byKey(
        const Key('hero-search-see-all-contacts'),
      );
      expect(seeAllContacts, findsOneWidget);

      await tester.tap(seeAllContacts);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 2);
    },
  );

  testWidgets(
    'HeroSearchBar navigates to contacts tab when tapping a contact suggestion',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededContact = _seedContact(
        id: 'c1',
        firstName: 'Marie',
        lastName: 'Durand',
        email: 'marie@example.com',
      );

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[],
        contacts: <Contact>[seededContact],
        transactions: <Transaction>[],
      );

      await _enterSearchQuery(tester, 'marie');

      final contactSuggestion = find.text('Marie Durand');
      expect(contactSuggestion, findsOneWidget);

      await tester.tap(contactSuggestion);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 2);
    },
  );

  testWidgets(
    'HeroSearchBar navigates to transactions tab when tapping see-all transactions',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededTransaction = _seedTransaction(id: 't1', reference: 'TX-001');

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[],
        contacts: <Contact>[],
        transactions: <Transaction>[seededTransaction],
      );

      await _enterSearchQuery(tester, 'tx-001');

      final seeAllTransactions = find.byKey(
        const Key('hero-search-see-all-transactions'),
      );
      expect(seeAllTransactions, findsOneWidget);

      await tester.tap(seeAllTransactions);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 3);
    },
  );

  testWidgets(
    'HeroSearchBar navigates to transactions tab when tapping a transaction suggestion',
    (tester) async {
      final controller = AppShellController();
      int? navigatedIndex;
      controller.bindNavigateToIndex((index) {
        navigatedIndex = index;
      });

      final seededTransaction = _seedTransaction(id: 't1', reference: 'TX-001');

      await _pumpSearchBar(
        tester,
        controller: controller,
        properties: <PropertyListItem>[],
        contacts: <Contact>[],
        transactions: <Transaction>[seededTransaction],
      );

      await _enterSearchQuery(tester, 'tx-001');

      final transactionSuggestion = find.text('TX-001');
      expect(transactionSuggestion, findsOneWidget);

      await tester.tap(transactionSuggestion);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 3);
    },
  );
}
