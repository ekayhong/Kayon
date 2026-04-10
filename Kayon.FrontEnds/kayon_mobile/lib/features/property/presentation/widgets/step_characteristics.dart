import 'package:flutter/material.dart';

class StepCharacteristics extends StatelessWidget {
  final TextEditingController livingAreaController;
  final TextEditingController landAreaController;
  final TextEditingController roomsCountController;
  final TextEditingController bedroomsCountController;
  final TextEditingController bathroomsCountController;
  final TextEditingController showerRoomsCountController;
  final TextEditingController toiletsCountController;
  final TextEditingController floorController;
  final TextEditingController buildingFloorsCountController;
  final TextEditingController constructionYearController;
  final TextEditingController constructionTypeController;
  final TextEditingController heatingTypeController;
  final TextEditingController kitchenTypeController;
  final TextEditingController livingRoomAreaController;
  final TextEditingController terraceAreaController;
  final TextEditingController gardenAreaController;
  final TextEditingController cadastralAreaController;
  final TextEditingController totalAreaController;
  final TextEditingController totalFloorAreaController;
  final TextEditingController groundFootprintAreaController;
  final TextEditingController groundFootprintController;
  final TextEditingController maxHeightController;
  final TextEditingController setbackDistanceController;
  final TextEditingController zoneAAreaController;
  final TextEditingController floorAliasController;
  final TextEditingController viewController;
  final TextEditingController exposureController;
  final TextEditingController generalConditionController;
  final bool isCoProperty;
  final ValueChanged<bool> onIsCoPropertyChanged;
  final TextEditingController lotsCountController;
  final TextEditingController coproAnnualChargesQuotaController;
  final TextEditingController coproTotalLotsController;
  final TextEditingController ongoingProceduresController;
  final TextEditingController nominationTypeController;
  final bool hasBackupPlan;
  final ValueChanged<bool> onHasBackupPlanChanged;
  final bool isCarrezLaw;
  final ValueChanged<bool> onIsCarrezLawChanged;
  final String? selectedEnergyLabel;
  final ValueChanged<String?> onEnergyLabelChanged;
  final String? selectedClimateLabel;
  final ValueChanged<String?> onClimateLabelChanged;
  final TextEditingController energyCostMinMaxController;
  final TextEditingController energyReferenceYearController;
  final String? selectedOrientation;
  final Function(String?) onOrientationChanged;
  final bool showFloorField;
  final bool showRoomFields;
  final bool showLandAreaField;

  const StepCharacteristics({
    super.key,
    required this.livingAreaController,
    required this.landAreaController,
    required this.roomsCountController,
    required this.bedroomsCountController,
    required this.bathroomsCountController,
    required this.showerRoomsCountController,
    required this.toiletsCountController,
    required this.floorController,
    required this.buildingFloorsCountController,
    required this.constructionYearController,
    required this.constructionTypeController,
    required this.heatingTypeController,
    required this.kitchenTypeController,
    required this.livingRoomAreaController,
    required this.terraceAreaController,
    required this.gardenAreaController,
    required this.cadastralAreaController,
    required this.totalAreaController,
    required this.totalFloorAreaController,
    required this.groundFootprintAreaController,
    required this.groundFootprintController,
    required this.maxHeightController,
    required this.setbackDistanceController,
    required this.zoneAAreaController,
    required this.floorAliasController,
    required this.viewController,
    required this.exposureController,
    required this.generalConditionController,
    required this.isCoProperty,
    required this.onIsCoPropertyChanged,
    required this.lotsCountController,
    required this.coproAnnualChargesQuotaController,
    required this.coproTotalLotsController,
    required this.ongoingProceduresController,
    required this.nominationTypeController,
    required this.hasBackupPlan,
    required this.onHasBackupPlanChanged,
    required this.isCarrezLaw,
    required this.onIsCarrezLawChanged,
    required this.selectedEnergyLabel,
    required this.onEnergyLabelChanged,
    required this.selectedClimateLabel,
    required this.onClimateLabelChanged,
    required this.energyCostMinMaxController,
    required this.energyReferenceYearController,
    required this.selectedOrientation,
    required this.onOrientationChanged,
    required this.showFloorField,
    required this.showRoomFields,
    required this.showLandAreaField,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Surfaces', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: livingAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface habitable',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              if (showLandAreaField) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: landAreaController,
                    decoration: const InputDecoration(
                      labelText: 'Surface terrain',
                      border: OutlineInputBorder(),
                      suffixText: 'm²',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ],
          ),
          if (showRoomFields) ...[
            const SizedBox(height: 16),
            Text('Pièces', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: roomsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de pièces',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: bedroomsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Chambres',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: bathroomsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Salles de bain',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: showerRoomsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Salles d eau',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: toiletsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Toilettes',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          Text(
            'Autres caractéristiques',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              if (showFloorField) ...[
                Expanded(
                  child: TextFormField(
                    controller: floorController,
                    decoration: const InputDecoration(
                      labelText: 'Étage',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
              ],
              Expanded(
                child: TextFormField(
                  controller: buildingFloorsCountController,
                  decoration: const InputDecoration(
                    labelText: 'Etages immeuble',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue:
                      [
                        'Nord',
                        'Sud',
                        'Est',
                        'Ouest',
                        'Nord-Est',
                        'Nord-Ouest',
                        'Sud-Est',
                        'Sud-Ouest',
                      ].contains(selectedOrientation)
                      ? selectedOrientation
                      : null,
                  isExpanded: true,
                  items:
                      [
                            'Nord',
                            'Sud',
                            'Est',
                            'Ouest',
                            'Nord-Est',
                            'Nord-Ouest',
                            'Sud-Est',
                            'Sud-Ouest',
                          ]
                          .map(
                            (o) => DropdownMenuItem(value: o, child: Text(o)),
                          )
                          .toList(),
                  onChanged: onOrientationChanged,
                  decoration: const InputDecoration(
                    labelText: 'Orientation',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: constructionYearController,
                  decoration: const InputDecoration(
                    labelText: 'Annee construction',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: constructionTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Type construction',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: heatingTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Type de chauffage',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: kitchenTypeController,
                  decoration: const InputDecoration(
                    labelText: 'Type de cuisine',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: livingRoomAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface sejour',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: terraceAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface terrasse',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: gardenAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface jardin',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: cadastralAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface cadastrale',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: totalAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface totale',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: totalFloorAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface plancher totale',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: groundFootprintAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Emprise au sol (surface)',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: groundFootprintController,
                  decoration: const InputDecoration(
                    labelText: 'Emprise au sol',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: maxHeightController,
                  decoration: const InputDecoration(
                    labelText: 'Hauteur max',
                    border: OutlineInputBorder(),
                    suffixText: 'm',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: setbackDistanceController,
                  decoration: const InputDecoration(
                    labelText: 'Distance recul',
                    border: OutlineInputBorder(),
                    suffixText: 'm',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: zoneAAreaController,
                  decoration: const InputDecoration(
                    labelText: 'Surface zone A',
                    border: OutlineInputBorder(),
                    suffixText: 'm²',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: floorAliasController,
                  decoration: const InputDecoration(
                    labelText: 'Alias etage',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: viewController,
                  decoration: const InputDecoration(
                    labelText: 'Vue',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: exposureController,
                  decoration: const InputDecoration(
                    labelText: 'Exposition',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: generalConditionController,
            decoration: const InputDecoration(
              labelText: 'Etat general',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          Text('Energie', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue:
                      [
                        'A',
                        'B',
                        'C',
                        'D',
                        'E',
                        'F',
                        'G',
                      ].contains(selectedEnergyLabel)
                      ? selectedEnergyLabel
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Etiquette energie',
                    border: OutlineInputBorder(),
                  ),
                  items: ['A', 'B', 'C', 'D', 'E', 'F', 'G']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: onEnergyLabelChanged,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue:
                      [
                        'A',
                        'B',
                        'C',
                        'D',
                        'E',
                        'F',
                        'G',
                      ].contains(selectedClimateLabel)
                      ? selectedClimateLabel
                      : null,
                  decoration: const InputDecoration(
                    labelText: 'Etiquette climat',
                    border: OutlineInputBorder(),
                  ),
                  items: ['A', 'B', 'C', 'D', 'E', 'F', 'G']
                      .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                      .toList(),
                  onChanged: onClimateLabelChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: energyCostMinMaxController,
                  decoration: const InputDecoration(
                    labelText: 'Cout energie estime',
                    border: OutlineInputBorder(),
                    suffixText: 'EUR',
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: energyReferenceYearController,
                  decoration: const InputDecoration(
                    labelText: 'Annee reference energie',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Copropriete', style: Theme.of(context).textTheme.titleMedium),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Bien en copropriete'),
            value: isCoProperty,
            onChanged: onIsCoPropertyChanged,
          ),
          if (isCoProperty) ...[
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: lotsCountController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de lots',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: coproAnnualChargesQuotaController,
                    decoration: const InputDecoration(
                      labelText: 'Quote-part charges annuelles',
                      border: OutlineInputBorder(),
                      suffixText: 'EUR',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: coproTotalLotsController,
                    decoration: const InputDecoration(
                      labelText: 'Nombre total de lots',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: nominationTypeController,
                    decoration: const InputDecoration(
                      labelText: 'Type de nomination',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: ongoingProceduresController,
              decoration: const InputDecoration(
                labelText: 'Procedures en cours',
                border: OutlineInputBorder(),
              ),
              maxLines: 2,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Plan de sauvegarde'),
              value: hasBackupPlan,
              onChanged: onHasBackupPlanChanged,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Loi Carrez'),
              value: isCarrezLaw,
              onChanged: onIsCarrezLawChanged,
            ),
          ],
        ],
      ),
    );
  }
}
