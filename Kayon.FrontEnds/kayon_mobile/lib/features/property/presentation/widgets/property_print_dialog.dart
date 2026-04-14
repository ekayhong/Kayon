import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/services/dio_service.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/utils/pdf_helper.dart';
import '../../../agency/domain/entities/address.dart' as agency_entity;
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../document/domain/entities/document_template.dart';
import '../../../document/presentation/providers/document_providers.dart';
import '../../../document/presentation/widgets/template_pdf_preview.dart';
import '../../../../shared/widgets/agency_warning_widget.dart';
import '../../../user/presentation/providers/profile_providers.dart';
import '../../domain/entities/property.dart';

class PropertyPrintDialog extends ConsumerStatefulWidget {
  final Property property;
  final List<Property>? selectedProperties;

  const PropertyPrintDialog({
    super.key,
    required this.property,
    this.selectedProperties,
  });

  @override
  ConsumerState<PropertyPrintDialog> createState() =>
      _PropertyPrintDialogState();
}

class _PropertyPrintDialogState extends ConsumerState<PropertyPrintDialog> {
  String? _selectedTemplateId;
  bool _isGenerating = false;
  String? _errorMessage;

  List<Property> get _effectiveProperties =>
      widget.selectedProperties?.isNotEmpty == true
      ? widget.selectedProperties!
      : [widget.property];

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(documentTemplatesProvider);
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final effectiveAgencyId = _resolveEffectiveAgencyId(currentAgencyId);
    final hasAgencySelected = effectiveAgencyId.isNotEmpty;
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Dialog(
      child: SizedBox(
        width: isDesktop ? 900 : double.infinity,
        height: isDesktop ? 600 : MediaQuery.of(context).size.height * 0.8,
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  Icon(Icons.print, color: AppColors.deepBlue),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Imprimer un document',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _effectiveProperties.length == 1
                              ? widget.property.title
                              : '${_effectiveProperties.length} biens selectionnes',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            if (!hasAgencySelected)
              const AgencyWarningWidget(
                message:
                    'Veuillez sélectionner une agence avant de générer un document.',
              ),
            // Content
            Expanded(
              child: isDesktop
                  ? Row(
                      children: [
                        // Liste des templates
                        SizedBox(
                          width: 300,
                          child: templatesAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stack) =>
                                Center(child: Text('Erreur: $error')),
                            data: (templates) {
                              final compatibleTemplates =
                                  _filterCompatibleTemplates(templates);
                              if (compatibleTemplates.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'Aucun template compatible avec la selection',
                                  ),
                                );
                              }
                              return ListView.builder(
                                itemCount: compatibleTemplates.length,
                                itemBuilder: (context, index) {
                                  final template = compatibleTemplates[index];
                                  final isSelected =
                                      _selectedTemplateId == template.id;
                                  return ListTile(
                                    selected: isSelected,
                                    selectedTileColor: AppColors.deepBlue
                                        .withValues(alpha: 0.1),
                                    leading: Icon(
                                      Icons.description,
                                      color: isSelected
                                          ? AppColors.deepBlue
                                          : Colors.grey,
                                    ),
                                    title: Text(
                                      template.name,
                                      style: TextStyle(
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    subtitle: Text(
                                      template.category.label,
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _selectedTemplateId = template.id;
                                        _errorMessage = null;
                                      });
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        // Aperçu
                        if (_selectedTemplateId != null)
                          Expanded(
                            child: Container(
                              decoration: BoxDecoration(
                                border: Border(
                                  left: BorderSide(color: Colors.grey.shade300),
                                ),
                              ),
                              child: TemplatePdfPreview(
                                key: ValueKey(_selectedTemplateId),
                                templateId: _selectedTemplateId!,
                              ),
                            ),
                          ),
                      ],
                    )
                  : Column(
                      children: [
                        // Liste des templates (mobile)
                        Expanded(
                          child: templatesAsync.when(
                            loading: () => const Center(
                              child: CircularProgressIndicator(),
                            ),
                            error: (error, stack) =>
                                Center(child: Text('Erreur: $error')),
                            data: (templates) {
                              final compatibleTemplates =
                                  _filterCompatibleTemplates(templates);
                              if (compatibleTemplates.isEmpty) {
                                return const Center(
                                  child: Text(
                                    'Aucun template compatible avec la selection',
                                  ),
                                );
                              }
                              return ListView.builder(
                                itemCount: compatibleTemplates.length,
                                itemBuilder: (context, index) {
                                  final template = compatibleTemplates[index];
                                  final isSelected =
                                      _selectedTemplateId == template.id;
                                  return ListTile(
                                    selected: isSelected,
                                    selectedTileColor: AppColors.deepBlue
                                        .withValues(alpha: 0.1),
                                    leading: Icon(
                                      Icons.description,
                                      color: isSelected
                                          ? AppColors.deepBlue
                                          : Colors.grey,
                                    ),
                                    title: Text(
                                      template.name,
                                      style: TextStyle(
                                        fontWeight: isSelected
                                            ? FontWeight.w600
                                            : FontWeight.normal,
                                      ),
                                    ),
                                    subtitle: Text(
                                      template.category.label,
                                      style: TextStyle(fontSize: 12),
                                    ),
                                    onTap: () {
                                      setState(() {
                                        _selectedTemplateId = template.id;
                                        _errorMessage = null;
                                      });
                                    },
                                  );
                                },
                              );
                            },
                          ),
                        ),
                        // Aperçu (mobile)
                        if (_selectedTemplateId != null)
                          Container(
                            height: 300,
                            decoration: BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Colors.grey.shade300),
                              ),
                            ),
                            child: TemplatePdfPreview(
                              key: ValueKey(_selectedTemplateId),
                              templateId: _selectedTemplateId!,
                            ),
                          ),
                      ],
                    ),
            ),
            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (_errorMessage != null)
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.red, fontSize: 13),
                      ),
                    ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Annuler'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed:
                        _selectedTemplateId != null &&
                            !_isGenerating &&
                            hasAgencySelected
                        ? _generateDocument
                        : null,
                    icon: _isGenerating
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.print, size: 20),
                    label: Text(_isGenerating ? 'Génération...' : 'Générer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _generateDocument() async {
    if (_selectedTemplateId == null) return;

    final currentAgencyId = ref.read(currentAgencyProvider);
    final effectiveAgencyId = _resolveEffectiveAgencyId(currentAgencyId);
    if (effectiveAgencyId.isEmpty) {
      setState(() {
        _errorMessage =
            'Veuillez sélectionner une agence avant de générer un document.';
      });
      return;
    }

    setState(() {
      _isGenerating = true;
      _errorMessage = null;
    });

    try {
      final dioService = getIt<DioService>();
      final currentUser = ref.read(currentUserProvider);
      List<agency_entity.Agency>? agencies;
      try {
        agencies = await ref.read(userAgenciesProvider.future);
      } catch (_) {
        final agenciesState = ref.read(userAgenciesProvider);
        agencies = agenciesState.maybeWhen(
          data: (value) => value,
          orElse: () => null,
        );
      }
      final selectedAgency = _resolveSelectedAgency(
        effectiveAgencyId,
        agencies,
      );

      if (selectedAgency == null) {
        throw Exception(
          'Agence introuvable pour la sélection courante. Veuillez sélectionner une autre agence.',
        );
      }

      final isBatchGeneration = _effectiveProperties.length > 1;
      var generatedCount = 0;
      final failedProperties = <String>[];

      for (final property in _effectiveProperties) {
        try {
          await _generateDocumentForProperty(
            property: property,
            dioService: dioService,
            currentUser: currentUser,
            selectedAgency: selectedAgency,
            openGeneratedPdf: !isBatchGeneration || generatedCount == 0,
          );
          generatedCount += 1;
        } catch (e) {
          failedProperties.add('${property.title}: $e');
        }
      }

      if (generatedCount == 0) {
        throw Exception(
          failedProperties.isNotEmpty
              ? failedProperties.first
              : 'Aucun document n\'a pu etre genere',
        );
      }

      if (mounted) {
        Navigator.of(context).pop();
        final isBatch = _effectiveProperties.length > 1;
        final hasFailures = failedProperties.isNotEmpty;
        final message = !isBatch
            ? 'Document généré avec succès'
            : hasFailures
            ? '$generatedCount/${_effectiveProperties.length} documents générés (premier ouvert)'
            : '${_effectiveProperties.length} documents générés (premier ouvert)';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(message),
            backgroundColor: hasFailures ? Colors.orange : Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: $e';
      });
    } finally {
      setState(() {
        _isGenerating = false;
      });
    }
  }

  Future<void> _generateDocumentForProperty({
    required Property property,
    required DioService dioService,
    required dynamic currentUser,
    required agency_entity.Agency? selectedAgency,
    required bool openGeneratedPdf,
  }) async {
    // Préparer les données du bien
    final priceValue = property.netSellerPrice ?? property.monthlyRent ?? 0;
    final propertyPrice = priceValue
        .toStringAsFixed(0)
        .replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]} ',
        );

    debugPrint(
      'DEBUG PRICE: transactionType=${_safeEnumLikeName(property.transactionType)}, netSellerPrice=${property.netSellerPrice}, monthlyRent=${property.monthlyRent}, finalPrice=$propertyPrice',
    );
    debugPrint(
      'DEBUG PROPERTY: id=${property.id}, title=${property.title}, mediasCount=${property.medias.length}',
    );
    if (property.medias.isNotEmpty) {
      debugPrint('DEBUG FIRST MEDIA: url=${property.medias.first.url}');
    }

    final now = DateTime.now();
    final data = {
      'property': {
        'id': property.id,
        'title': property.title,
        'propertyCode': property.propertyCode ?? '',
        'reference': property.propertyCode ?? '',
        'internalCode': property.internalCode ?? '',
        'keyNumber': property.keyNumber ?? '',
        'description': property.description ?? '',
        'type': _safeEnumLikeName(property.propertyType),
        'transactionType': _safeEnumLikeName(property.transactionType),
        'status': _safeEnumLikeName(property.status),
        'price': propertyPrice,
        'netSellerPrice': property.netSellerPrice,
        'agencyFeesIncludedPrice': property.agencyFeesIncludedPrice,
        'monthlyRent': property.monthlyRent,
        'monthlyCharges': property.monthlyCharges,
        'propertyTax': property.propertyTax,
        'housingTax': property.housingTax,
        'agencyCommission': property.agencyCommission,
        'securityDeposit': property.securityDeposit,
        'rentalAgencyFees': property.rentalAgencyFees,
        'minRent': property.minRent,
        'maxRent': property.maxRent,
        'rentalType': property.rentalType ?? '',
        'rentalDuration': property.rentalDuration,
        'averageAnnualCharges': property.averageAnnualCharges,
        'chargeDetails': property.chargeDetails ?? '',
        'hotWaterType': property.hotWaterType ?? '',
        'zoneTendue': property.zoneTendue,
        'interdictionLouer': property.interdictionLouer,
        'beddingsCount': property.beddingsCount,
        'minOccupants': property.minOccupants,
        'maxOccupants': property.maxOccupants,
        'tenantPercentageRent': property.tenantPercentageRent,
        'tenantSelectionFees': property.tenantSelectionFees,
        'leaseWritingFees': property.leaseWritingFees,
        'fileFees': property.fileFees,
        'inventoryFees': property.inventoryFees,
        'otherAgencyFees': property.otherAgencyFees,
        'autoCalculateTenantFees': property.autoCalculateTenantFees,
        'percentageBasedCalculation': property.percentageBasedCalculation,
        'landlordPercentageRent': property.landlordPercentageRent,
        'landlordSelectionFees': property.landlordSelectionFees,
        'landlordLeaseWritingFees': property.landlordLeaseWritingFees,
        'landlordFileFees': property.landlordFileFees,
        'landlordInventoryFees': property.landlordInventoryFees,
        'landlordOtherAgencyFees': property.landlordOtherAgencyFees,
        'landlordTotalFees': property.landlordTotalFees,
        'autoCalculateLandlordFees': property.autoCalculateLandlordFees,
        'landlordPercentageBasedCalculation':
            property.landlordPercentageBasedCalculation,
        'livingArea': property.livingArea?.toString() ?? '',
        'landArea': property.landArea?.toString() ?? '',
        'totalArea': property.totalArea,
        'livingRoomArea': property.livingRoomArea,
        'terraceArea': property.terraceArea,
        'gardenArea': property.gardenArea,
        'cadastralArea': property.cadastralArea,
        'totalFloorArea': property.totalFloorArea,
        'groundFootprintArea': property.groundFootprintArea,
        'groundFootprint': property.groundFootprint,
        'maxHeight': property.maxHeight,
        'setbackDistance': property.setbackDistance,
        'zoneAArea': property.zoneAArea,
        'rooms': property.roomsCount?.toString() ?? '',
        'bedrooms': property.bedroomsCount?.toString() ?? '',
        'bathrooms': property.bathroomsCount?.toString() ?? '',
        'roomsCount': property.roomsCount,
        'bedroomsCount': property.bedroomsCount,
        'bathroomsCount': property.bathroomsCount,
        'showerRoomsCount': property.showerRoomsCount,
        'toiletsCount': property.toiletsCount,
        'floor': property.floor?.toString() ?? '',
        'buildingFloorsCount': property.buildingFloorsCount,
        'orientation': property.orientation ?? '',
        'constructionYear': property.constructionYear?.toString() ?? '',
        'constructionType': property.constructionType ?? '',
        'heatingType': property.heatingType ?? '',
        'kitchenType': property.kitchenType ?? '',
        'floorAlias': property.floorAlias ?? '',
        'view': property.view ?? '',
        'exposure': property.exposure ?? '',
        'generalCondition': property.generalCondition ?? '',
        'isCoProperty': property.isCoProperty,
        'lotsCount': property.lotsCount,
        'coproAnnualChargesQuota': property.coproAnnualChargesQuota,
        'coproTotalLots': property.coproTotalLots,
        'ongoingProcedures': property.ongoingProcedures ?? '',
        'nominationType': property.nominationType ?? '',
        'hasBackupPlan': property.hasBackupPlan,
        'isCarrezLaw': property.isCarrezLaw,
        'energyLabel': property.energyLabel,
        'climateLabel': property.climateLabel,
        'energyCostMinMax': property.energyCostMinMax,
        'energyReferenceYear': property.energyReferenceYear,
        'energyDiagnosis': property.energyLabel,
        'authorizedActivity': property.authorizedActivity ?? '',
        'legalForm': property.legalForm ?? '',
        'leaseType': property.leaseType ?? '',
        'chargePeriodicity': property.chargePeriodicity ?? '',
        'rentPeriodicity': property.rentPeriodicity ?? '',
        'paymentFrequency': property.paymentFrequency ?? '',
        'propertyTaxChargedToTenant': property.propertyTaxChargedToTenant,
        'sector': property.sector ?? '',
        'publicTown': property.publicTown ?? '',
        'publicPostalCode': property.publicPostalCode ?? '',
        'propertyNature': property.propertyNature ?? '',
        'availableDate': _formatIsoDate(property.availableDate),
        'reducedFeesDate': _formatIsoDate(property.reducedFeesDate),
        'listedDate': _formatIsoDate(property.listedDate),
        'soldDate': _formatIsoDate(property.soldDate),
        'mandateType': property.mandateType ?? '',
        'mandateNumber': property.mandateNumber ?? '',
        'mandateStartDate': _formatIsoDate(property.mandateStartDate),
        'mandateEndDate': _formatIsoDate(property.mandateEndDate),
        'landRegistryReference': property.landRegistryReference ?? '',
        'lotNumber': property.lotNumber ?? '',
        'privateComment': property.privateComment ?? '',
        'isSignboardDisplayed': property.isSignboardDisplayed,
        'isWindowDisplayEnabled': property.isWindowDisplayEnabled,
        'owner': property.owner ?? '',
        'buyerContact': property.buyerContact ?? '',
        'ownerContactId': property.ownerContactId ?? '',
        'notaryContactId': property.notaryContactId ?? '',
        'syndicContactId': property.syndicContactId ?? '',
        'salesOrigin': property.salesOrigin ?? '',
        'saleReason': property.saleReason ?? '',
        'agencyId': property.agencyId ?? '',
        'negotiatorUserId': property.negotiatorUserId,
        'address': {
          'street': property.address.street ?? '',
          'city': property.address.city ?? '',
          'postalCode': property.address.postalCode ?? '',
          'zipCode': property.address.postalCode ?? '',
          'district': property.address.district ?? '',
          'country': property.address.country ?? '',
        },
        'medias': property.medias
            .map(
              (media) => {
                'id': media.id,
                'url': media.url,
                'type': _safeEnumLikeName(media.type),
                'description': media.description ?? '',
                'order': media.order,
              },
            )
            .toList(),
      },
      'date': {
        'today': now.toIso8601String().substring(0, 10),
        'now': now.toIso8601String().substring(0, 16).replaceAll('T', ' '),
        'year': now.year,
        'month': now.month,
        'day': now.day,
      },
      'agency': {
        'id': selectedAgency?.id ?? '',
        'code': selectedAgency?.code ?? '',
        'name': selectedAgency?.legalName ?? '',
        'logo': _resolveLogoUrl(selectedAgency?.logoUrl) ?? '',
        'logoUrl': _resolveLogoUrl(selectedAgency?.logoUrl) ?? '',
        'email': selectedAgency?.email ?? '',
        'phone': selectedAgency?.phone ?? '',
        'address': selectedAgency?.address.toString() ?? '',
        'website': selectedAgency?.website ?? '',
        'siret': selectedAgency?.businessId ?? '',
        'businessId': selectedAgency?.businessId ?? '',
        'establishmentId': selectedAgency?.establishmentId ?? '',
        'legalForm': selectedAgency?.legalForm ?? '',
        'nafApeCode': selectedAgency?.nafApeCode ?? '',
        'managerName': selectedAgency?.managerName ?? '',
        'vatIntraCommunity': selectedAgency?.vatIntraCommunity ?? '',
        'geographicArea': selectedAgency?.geographicArea ?? '',
        'brandColor': selectedAgency?.brandColor ?? '',
      },
      'agent': {
        'id': currentUser?.id ?? '',
        'firstName': currentUser?.firstName ?? '',
        'lastName': currentUser?.lastName ?? '',
        'fullName': currentUser?.fullName ?? '',
        'email': currentUser?.email ?? '',
        'phone': currentUser?.phoneNumber ?? '',
        'title': _safeRoleDisplayName(currentUser?.role),
        'role': _safeEnumLikeName(currentUser?.role),
        'civility': _safeEnumLikeName(currentUser?.civility),
      },
    };

    // Appeler l'API de génération avec authentification via documentsClient
    final response = await dioService.documentsClient.post(
      ApiConstants.documentGenerateEndpoint,
      data: {
        'templateId': _selectedTemplateId,
        'data': data,
        'propertyId': property.id,
      },
    );

    if (response.data['success'] == true) {
      final fileUrl = response.data['data']['fileUrl'];

      if (openGeneratedPdf) {
        await _downloadAndOpenPdf(fileUrl, property.id);
      }
    } else {
      throw Exception(response.data['message'] ?? 'Erreur de génération');
    }
  }

  String _resolveEffectiveAgencyId(String? selectedAgencyId) {
    if (selectedAgencyId != null && selectedAgencyId.trim().isNotEmpty) {
      return selectedAgencyId.trim();
    }

    final agencyIds = _effectiveProperties
        .map((property) => (property.agencyId ?? '').trim())
        .where((id) => id.isNotEmpty)
        .toSet();

    if (agencyIds.length == 1) {
      return agencyIds.first;
    }

    return '';
  }

  agency_entity.Agency? _resolveSelectedAgency(
    String selectedAgencyId,
    List<agency_entity.Agency>? agencies,
  ) {
    if (agencies == null || agencies.isEmpty) {
      return null;
    }

    for (final agency in agencies) {
      if (agency.id == selectedAgencyId) {
        return agency;
      }
    }

    return null;
  }

  List<DocumentTemplate> _filterCompatibleTemplates(
    List<DocumentTemplate> templates,
  ) {
    final selectedProperties = _effectiveProperties;
    return templates.where((template) {
      return selectedProperties.every(
        (property) => _isTemplateCompatible(template, property),
      );
    }).toList();
  }

  bool _isTemplateCompatible(DocumentTemplate template, Property property) {
    final propertyMatches =
        template.propertyType == null ||
        template.propertyType == property.propertyType;
    final transactionMatches =
        template.transactionType == null ||
        template.transactionType == property.transactionType;
    return propertyMatches && transactionMatches;
  }

  String _formatIsoDate(DateTime? date) {
    if (date == null) {
      return '';
    }
    return date.toIso8601String().substring(0, 10);
  }

  String? _resolveLogoUrl(String? rawLogoUrl) {
    if (rawLogoUrl == null || rawLogoUrl.trim().isEmpty) {
      return null;
    }

    final trimmed = rawLogoUrl.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return trimmed;
    }

    final base = ApiConstants.baseUrl.replaceFirst(RegExp(r'/api$'), '');
    final path = trimmed.replaceFirst(RegExp(r'^/+'), '');
    return '$base/$path';
  }

  String _safeRoleDisplayName(dynamic role) {
    if (role == null) {
      return '';
    }

    try {
      final displayName = role.displayName;
      if (displayName is String && displayName.trim().isNotEmpty) {
        return displayName;
      }
    } catch (_) {
      // Fallback handled below.
    }

    return _safeEnumLikeName(role);
  }

  String _safeEnumLikeName(dynamic value) {
    if (value == null) {
      return '';
    }

    try {
      if (value is Enum) {
        return value.name;
      }
    } catch (_) {
      // Ignore and fallback below.
    }

    try {
      final name = value.name;
      if (name is String && name.trim().isNotEmpty) {
        return name;
      }
    } catch (_) {
      // Ignore and fallback below.
    }

    final asString = value.toString();
    return asString == 'null' ? '' : asString;
  }

  Future<void> _downloadAndOpenPdf(String fileUrl, String propertyId) async {
    try {
      final dioService = getIt<DioService>();
      final token = await TokenService.getAccessToken();
      final fileName =
          'document_${propertyId}_${DateTime.now().millisecondsSinceEpoch}.pdf';

      await PdfHelper.downloadAndOpenPdf(
        fileUrl,
        fileName,
        dioClient: dioService.client,
        headers: token != null ? {'Authorization': 'Bearer $token'} : null,
      );
    } catch (e) {
      throw Exception('Erreur lors du téléchargement: $e');
    }
  }
}
