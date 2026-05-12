import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kayon_mobile/features/agency/domain/entities/address.dart';
import 'package:kayon_mobile/features/agency/presentation/providers/agency_context_provider.dart';

void main() {
  Agency buildAgency(String id, String name) {
    return Agency(
      id: id,
      legalName: name,
      address: Address(country: 'France'),
      phone: '0102030405',
      email: 'contact@$id.test',
    );
  }

  Future<void> flushMicrotasks() async {
    await Future<void>.delayed(Duration.zero);
    await Future<void>.delayed(Duration.zero);
  }

  test('auto-selects single agency only before user choice', () async {
    final agency = buildAgency('agency-1', 'Agence Unique');

    final container = ProviderContainer(
      overrides: [
        userAgenciesProvider.overrideWith((ref) async => [agency]),
      ],
    );
    addTearDown(container.dispose);

    // Trigger notifier build + provider resolution.
    container.read(currentAgencyProvider);
    await container.read(userAgenciesProvider.future);
    await flushMicrotasks();

    expect(container.read(currentAgencyProvider), equals('agency-1'));
  });

  test('keeps null when user explicitly selects all agencies', () async {
    final agency = buildAgency('agency-1', 'Agence Unique');

    final container = ProviderContainer(
      overrides: [
        userAgenciesProvider.overrideWith((ref) async => [agency]),
      ],
    );
    addTearDown(container.dispose);

    // Trigger notifier build and let first auto-select happen.
    container.read(currentAgencyProvider);
    await container.read(userAgenciesProvider.future);
    await flushMicrotasks();

    // User selects all agencies explicitly.
    container.read(currentAgencyProvider.notifier).selectAll();
    expect(container.read(currentAgencyProvider), isNull);

    // Simulate a agencies refresh: notifier listener should NOT auto-select again.
    container.invalidate(userAgenciesProvider);
    await container.read(userAgenciesProvider.future);
    await flushMicrotasks();

    expect(container.read(currentAgencyProvider), isNull);
  });
}
