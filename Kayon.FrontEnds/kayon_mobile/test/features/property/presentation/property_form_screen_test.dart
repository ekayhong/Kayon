import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/features/agency/presentation/providers/agency_context_provider.dart';
import 'package:kayon_mobile/features/property/data/datasources/media_remote_datasource.dart';
import 'package:kayon_mobile/features/property/domain/entities/property.dart';
import 'package:kayon_mobile/features/property/presentation/property_form_screen.dart';
import 'package:kayon_mobile/features/property/presentation/providers/property_providers.dart';
import 'package:mockito/mockito.dart';

class MockMediaRemoteDatasource extends Mock implements MediaRemoteDatasource {}

Property _seedProperty() {
  final now = DateTime(2026, 1, 1);
  return Property(
    id: 'p1',
    propertyType: PropertyType.apartment,
    transactionType: TransactionType.sale,
    status: PropertyStatus.available,
    title: 'Appartement test',
    netSellerPrice: 250000,
    livingArea: 72,
    roomsCount: 3,
    agencyId: 'agency-1',
    address: PropertyAddress(
      street: '1 rue de la Paix',
      postalCode: '75001',
      city: 'Paris',
      country: 'France',
    ),
    negotiatorUserId: 'user-1',
    medias: const [],
    createdAt: now,
  );
}

void main() {
  testWidgets('PropertyFormScreen advances to the next step in edit mode', (
    tester,
  ) async {
    final mediaDataSource = MockMediaRemoteDatasource();
    final property = _seedProperty();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          mediaRemoteDatasourceProvider.overrideWithValue(mediaDataSource),
          userAgenciesProvider.overrideWith((ref) {
            return Future.value(const []);
          }),
        ],
        child: MaterialApp(home: PropertyFormScreen(property: property)),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Suivant'), findsOneWidget);
    expect(find.text('Recherche adresse (BAN)'), findsNothing);

    await tester.tap(find.text('Suivant'));
    await tester.pumpAndSettle();

    expect(find.text('Recherche adresse (BAN)'), findsOneWidget);
  });
}
