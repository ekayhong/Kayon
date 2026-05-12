import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/property.dart';

enum PropertyFormStepId {
  quickIntake,
  general,
  characteristics,
  address,
  rooms,
  photos,
}

class PropertyWorkflowInput {
  const PropertyWorkflowInput({
    required this.propertyType,
    required this.transactionType,
    this.city,
    this.price,
    this.livingArea,
  });

  final PropertyType propertyType;
  final TransactionType transactionType;
  final String? city;
  final double? price;
  final double? livingArea;
}

class PropertyWorkflowConfig {
  const PropertyWorkflowConfig({
    required this.visibleSteps,
    required this.showFloorField,
    required this.showRoomFields,
    required this.showLandAreaField,
    required this.hints,
    this.notaryFeesMin,
    this.notaryFeesMax,
    this.tenantFeesEstimate,
  });

  final List<PropertyFormStepId> visibleSteps;
  final bool showFloorField;
  final bool showRoomFields;
  final bool showLandAreaField;
  final List<String> hints;
  final double? notaryFeesMin;
  final double? notaryFeesMax;
  final double? tenantFeesEstimate;
}

class PropertyWorkflowEngine {
  const PropertyWorkflowEngine();

  PropertyWorkflowConfig build(PropertyWorkflowInput input) {
    final hints = <String>[];

    final isParis = (input.city ?? '').trim().toLowerCase() == 'paris';
    final isRental = input.transactionType == TransactionType.rental;
    final isSale = input.transactionType == TransactionType.sale;

    final showFloorField =
        input.propertyType == PropertyType.apartment ||
        input.propertyType == PropertyType.building ||
        input.propertyType == PropertyType.office;

    final showRoomFields =
        input.propertyType != PropertyType.land &&
        input.propertyType != PropertyType.parking;

    final showLandAreaField =
        input.propertyType == PropertyType.house ||
        input.propertyType == PropertyType.land ||
        input.propertyType == PropertyType.commercial;

    final visibleSteps = <PropertyFormStepId>[
      PropertyFormStepId.quickIntake,
      PropertyFormStepId.address,
      PropertyFormStepId.general,
      PropertyFormStepId.characteristics,
      PropertyFormStepId.rooms,
      PropertyFormStepId.photos,
    ];

    if (input.propertyType == PropertyType.land ||
        input.propertyType == PropertyType.parking ||
        input.propertyType == PropertyType.commercial) {
      visibleSteps.remove(PropertyFormStepId.rooms);
    }

    if (input.propertyType == PropertyType.house) {
      hints.add(
        'Maison individuelle: la copropriete est souvent non applicable.',
      );
    }

    if (input.propertyType == PropertyType.commercial) {
      hints.add('Commerce: verifier activites autorisees et type de bail.');
    }

    if (input.transactionType == TransactionType.lifeAnnuity) {
      hints.add('Viager: preparer bouquet, rente et conditions d\'occupation.');
      hints.add(
        'Viager: les details DPE/copro peuvent etre simplifies en premier passage.',
      );
    }

    if (input.transactionType == TransactionType.bareOwnership) {
      hints.add('Nue-propriete: verifier droits d\'usufruit et duree.');
    }

    if (isParis) {
      hints.add(
        'Paris: zone tendue probable, plafonds d\'honoraires locataire applicables.',
      );
    }

    double? notaryFeesMin;
    double? notaryFeesMax;
    if (isSale && input.price != null) {
      notaryFeesMin = input.price! * 0.07;
      notaryFeesMax = input.price! * 0.08;
      hints.add(
        'Vente: estimation frais de notaire calculee automatiquement (7-8%).',
      );
    }

    double? tenantFeesEstimate;
    if (isRental && input.livingArea != null) {
      final cappedRatePerM2 = isParis ? 15.0 : 11.0;
      tenantFeesEstimate = input.livingArea! * cappedRatePerM2;
      hints.add(
        'Location: estimation honoraires locataire calculee automatiquement.',
      );
    }

    return PropertyWorkflowConfig(
      visibleSteps: visibleSteps,
      showFloorField: showFloorField,
      showRoomFields: showRoomFields,
      showLandAreaField: showLandAreaField,
      hints: hints,
      notaryFeesMin: notaryFeesMin,
      notaryFeesMax: notaryFeesMax,
      tenantFeesEstimate: tenantFeesEstimate,
    );
  }
}

final propertyWorkflowEngineProvider = Provider<PropertyWorkflowEngine>(
  (ref) => const PropertyWorkflowEngine(),
);
