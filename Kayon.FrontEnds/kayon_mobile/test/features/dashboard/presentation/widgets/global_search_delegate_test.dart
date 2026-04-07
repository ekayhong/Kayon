import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/core/layout/app_shell_scope.dart';
import 'package:kayon_mobile/features/contact/domain/entities/contact.dart';
import 'package:kayon_mobile/features/contact/presentation/providers/contact_providers.dart';
import 'package:kayon_mobile/features/dashboard/presentation/widgets/global_search_delegate.dart';
import 'package:kayon_mobile/features/property/domain/entities/property_list_item.dart';
import 'package:kayon_mobile/features/property/presentation/providers/property_providers.dart';
import 'package:kayon_mobile/features/transaction/domain/entities/transaction.dart';
import 'package:kayon_mobile/features/transaction/presentation/providers/transaction_providers.dart';

Future<void> _pumpDelegateHarness(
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
      child: AppShellScope(
        controller: controller,
        child: MaterialApp(
          home: Scaffold(
            body: Consumer(
              builder: (context, ref, _) {
                return Center(
                  child: ElevatedButton(
                    onPressed: () {
                      showSearch<void>(
                        context: context,
                        delegate: GlobalSearchDelegate(ref),
                      );
                    },
                    child: const Text('Open search'),
                  ),
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets(
    'GlobalSearchDelegate navigates to properties tab when tapping see-all properties',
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

      await _pumpDelegateHarness(
        tester,
        controller: controller,
        properties: <PropertyListItem>[seededProperty],
        contacts: <Contact>[],
        transactions: <Transaction>[],
      );

      await tester.tap(find.text('Open search'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, 'paris');
      await tester.pumpAndSettle();

      final seeAllProperties = find.text('Voir tous les biens (1)');
      expect(seeAllProperties, findsOneWidget);

      await tester.tap(seeAllProperties);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 1);
    },
  );

  testWidgets(
    'GlobalSearchDelegate navigates to properties tab when tapping a property result',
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

      await _pumpDelegateHarness(
        tester,
        controller: controller,
        properties: <PropertyListItem>[seededProperty],
        contacts: <Contact>[],
        transactions: <Transaction>[],
      );

      await tester.tap(find.text('Open search'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(EditableText).first, 'paris');
      await tester.pumpAndSettle();

      final propertyResult = find.text('Appartement Paris');
      expect(propertyResult, findsOneWidget);

      await tester.tap(propertyResult);
      await tester.pumpAndSettle();

      expect(navigatedIndex, 1);
    },
  );
}
