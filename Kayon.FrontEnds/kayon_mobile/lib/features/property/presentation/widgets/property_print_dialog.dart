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
import '../../../user/presentation/providers/profile_providers.dart';
import '../../domain/entities/property.dart';

class PropertyPrintDialog extends ConsumerStatefulWidget {
  final Property property;

  const PropertyPrintDialog({super.key, required this.property});

  @override
  ConsumerState<PropertyPrintDialog> createState() =>
      _PropertyPrintDialogState();
}

class _PropertyPrintDialogState extends ConsumerState<PropertyPrintDialog> {
  String? _selectedTemplateId;
  bool _isGenerating = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    final templatesAsync = ref.watch(documentTemplatesProvider);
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
                          widget.property.title,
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
                              if (templates.isEmpty) {
                                return const Center(
                                  child: Text('Aucun template disponible'),
                                );
                              }
                              return ListView.builder(
                                itemCount: templates.length,
                                itemBuilder: (context, index) {
                                  final template = templates[index];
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
                              if (templates.isEmpty) {
                                return const Center(
                                  child: Text('Aucun template disponible'),
                                );
                              }
                              return ListView.builder(
                                itemCount: templates.length,
                                itemBuilder: (context, index) {
                                  final template = templates[index];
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
                    onPressed: _selectedTemplateId != null && !_isGenerating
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
      final currentAgencyId = ref.read(currentAgencyProvider);

      final selectedAgency = _resolveSelectedAgency(
        agencies,
        currentAgencyId,
        currentUser?.agencyId,
      );

      // Préparer les données du bien
      final priceValue =
          widget.property.netSellerPrice ?? widget.property.monthlyRent ?? 0;
      final propertyPrice = priceValue
          .toStringAsFixed(0)
          .replaceAllMapped(
            RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
            (Match m) => '${m[1]} ',
          );

      debugPrint(
        'DEBUG PRICE: transactionType=${widget.property.transactionType.name}, netSellerPrice=${widget.property.netSellerPrice}, monthlyRent=${widget.property.monthlyRent}, finalPrice=$propertyPrice',
      );
      debugPrint(
        'DEBUG PROPERTY: id=${widget.property.id}, title=${widget.property.title}, mediasCount=${widget.property.medias.length}',
      );
      if (widget.property.medias.isNotEmpty) {
        debugPrint(
          'DEBUG FIRST MEDIA: url=${widget.property.medias.first.url}',
        );
      }

      final now = DateTime.now();
      final data = {
        'property': {
          'id': widget.property.id,
          'title': widget.property.title,
          'propertyCode': widget.property.propertyCode ?? '',
          'reference': widget.property.propertyCode ?? '',
          'internalCode': widget.property.internalCode ?? '',
          'keyNumber': widget.property.keyNumber ?? '',
          'description': widget.property.description ?? '',
          'type': widget.property.propertyType.name,
          'transactionType': widget.property.transactionType.name,
          'status': widget.property.status.name,
          'price': propertyPrice,
          'netSellerPrice': widget.property.netSellerPrice,
          'agencyFeesIncludedPrice': widget.property.agencyFeesIncludedPrice,
          'monthlyRent': widget.property.monthlyRent,
          'monthlyCharges': widget.property.monthlyCharges,
          'propertyTax': widget.property.propertyTax,
          'housingTax': widget.property.housingTax,
          'agencyCommission': widget.property.agencyCommission,
          'securityDeposit': widget.property.securityDeposit,
          'rentalAgencyFees': widget.property.rentalAgencyFees,
          'minRent': widget.property.minRent,
          'maxRent': widget.property.maxRent,
          'rentalType': widget.property.rentalType ?? '',
          'rentalDuration': widget.property.rentalDuration,
          'averageAnnualCharges': widget.property.averageAnnualCharges,
          'chargeDetails': widget.property.chargeDetails ?? '',
          'hotWaterType': widget.property.hotWaterType ?? '',
          'zoneTendue': widget.property.zoneTendue,
          'interdictionLouer': widget.property.interdictionLouer,
          'beddingsCount': widget.property.beddingsCount,
          'minOccupants': widget.property.minOccupants,
          'maxOccupants': widget.property.maxOccupants,
          'tenantPercentageRent': widget.property.tenantPercentageRent,
          'tenantSelectionFees': widget.property.tenantSelectionFees,
          'leaseWritingFees': widget.property.leaseWritingFees,
          'fileFees': widget.property.fileFees,
          'inventoryFees': widget.property.inventoryFees,
          'otherAgencyFees': widget.property.otherAgencyFees,
          'autoCalculateTenantFees': widget.property.autoCalculateTenantFees,
          'percentageBasedCalculation':
              widget.property.percentageBasedCalculation,
          'landlordPercentageRent': widget.property.landlordPercentageRent,
          'landlordSelectionFees': widget.property.landlordSelectionFees,
          'landlordLeaseWritingFees': widget.property.landlordLeaseWritingFees,
          'landlordFileFees': widget.property.landlordFileFees,
          'landlordInventoryFees': widget.property.landlordInventoryFees,
          'landlordOtherAgencyFees': widget.property.landlordOtherAgencyFees,
          'landlordTotalFees': widget.property.landlordTotalFees,
          'autoCalculateLandlordFees':
              widget.property.autoCalculateLandlordFees,
          'landlordPercentageBasedCalculation':
              widget.property.landlordPercentageBasedCalculation,
          'livingArea': widget.property.livingArea?.toString() ?? '',
          'landArea': widget.property.landArea?.toString() ?? '',
          'totalArea': widget.property.totalArea,
          'livingRoomArea': widget.property.livingRoomArea,
          'terraceArea': widget.property.terraceArea,
          'gardenArea': widget.property.gardenArea,
          'cadastralArea': widget.property.cadastralArea,
          'totalFloorArea': widget.property.totalFloorArea,
          'groundFootprintArea': widget.property.groundFootprintArea,
          'groundFootprint': widget.property.groundFootprint,
          'maxHeight': widget.property.maxHeight,
          'setbackDistance': widget.property.setbackDistance,
          'zoneAArea': widget.property.zoneAArea,
          'rooms': widget.property.roomsCount?.toString() ?? '',
          'bedrooms': widget.property.bedroomsCount?.toString() ?? '',
          'bathrooms': widget.property.bathroomsCount?.toString() ?? '',
          'roomsCount': widget.property.roomsCount,
          'bedroomsCount': widget.property.bedroomsCount,
          'bathroomsCount': widget.property.bathroomsCount,
          'showerRoomsCount': widget.property.showerRoomsCount,
          'toiletsCount': widget.property.toiletsCount,
          'floor': widget.property.floor?.toString() ?? '',
          'buildingFloorsCount': widget.property.buildingFloorsCount,
          'orientation': widget.property.orientation ?? '',
          'constructionYear':
              widget.property.constructionYear?.toString() ?? '',
          'constructionType': widget.property.constructionType ?? '',
          'heatingType': widget.property.heatingType ?? '',
          'kitchenType': widget.property.kitchenType ?? '',
          'floorAlias': widget.property.floorAlias ?? '',
          'view': widget.property.view ?? '',
          'exposure': widget.property.exposure ?? '',
          'generalCondition': widget.property.generalCondition ?? '',
          'isCoProperty': widget.property.isCoProperty,
          'lotsCount': widget.property.lotsCount,
          'coproAnnualChargesQuota': widget.property.coproAnnualChargesQuota,
          'coproTotalLots': widget.property.coproTotalLots,
          'ongoingProcedures': widget.property.ongoingProcedures ?? '',
          'nominationType': widget.property.nominationType ?? '',
          'hasBackupPlan': widget.property.hasBackupPlan,
          'isCarrezLaw': widget.property.isCarrezLaw,
          'energyLabel': widget.property.energyLabel,
          'climateLabel': widget.property.climateLabel,
          'energyCostMinMax': widget.property.energyCostMinMax,
          'energyReferenceYear': widget.property.energyReferenceYear,
          'energyDiagnosis': widget.property.energyLabel,
          'authorizedActivity': widget.property.authorizedActivity ?? '',
          'legalForm': widget.property.legalForm ?? '',
          'leaseType': widget.property.leaseType ?? '',
          'chargePeriodicity': widget.property.chargePeriodicity ?? '',
          'rentPeriodicity': widget.property.rentPeriodicity ?? '',
          'paymentFrequency': widget.property.paymentFrequency ?? '',
          'propertyTaxChargedToTenant':
              widget.property.propertyTaxChargedToTenant,
          'sector': widget.property.sector ?? '',
          'publicTown': widget.property.publicTown ?? '',
          'publicPostalCode': widget.property.publicPostalCode ?? '',
          'propertyNature': widget.property.propertyNature ?? '',
          'availableDate': _formatIsoDate(widget.property.availableDate),
          'reducedFeesDate': _formatIsoDate(widget.property.reducedFeesDate),
          'listedDate': _formatIsoDate(widget.property.listedDate),
          'soldDate': _formatIsoDate(widget.property.soldDate),
          'mandateType': widget.property.mandateType ?? '',
          'mandateNumber': widget.property.mandateNumber ?? '',
          'mandateStartDate': _formatIsoDate(widget.property.mandateStartDate),
          'mandateEndDate': _formatIsoDate(widget.property.mandateEndDate),
          'landRegistryReference': widget.property.landRegistryReference ?? '',
          'lotNumber': widget.property.lotNumber ?? '',
          'privateComment': widget.property.privateComment ?? '',
          'isSignboardDisplayed': widget.property.isSignboardDisplayed,
          'isWindowDisplayEnabled': widget.property.isWindowDisplayEnabled,
          'owner': widget.property.owner ?? '',
          'buyerContact': widget.property.buyerContact ?? '',
          'ownerContactId': widget.property.ownerContactId ?? '',
          'notaryContactId': widget.property.notaryContactId ?? '',
          'syndicContactId': widget.property.syndicContactId ?? '',
          'salesOrigin': widget.property.salesOrigin ?? '',
          'saleReason': widget.property.saleReason ?? '',
          'agencyId': widget.property.agencyId ?? '',
          'negotiatorUserId': widget.property.negotiatorUserId,
          'address': {
            'street': widget.property.address.street ?? '',
            'city': widget.property.address.city ?? '',
            'postalCode': widget.property.address.postalCode ?? '',
            'zipCode': widget.property.address.postalCode ?? '',
            'district': widget.property.address.district ?? '',
            'country': widget.property.address.country ?? '',
          },
          'medias': widget.property.medias
              .map(
                (media) => {
                  'id': media.id,
                  'url': media.url,
                  'type': media.type.name,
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
          'title': currentUser?.role?.displayName ?? '',
          'role': currentUser?.role?.name ?? '',
          'civility': currentUser?.civility.name ?? '',
        },
      };

      // Appeler l'API de génération avec authentification via documentsClient
      final response = await dioService.documentsClient.post(
        ApiConstants.documentGenerateEndpoint,
        data: {
          'templateId': _selectedTemplateId,
          'data': data,
          'propertyId': widget.property.id,
        },
      );

      if (response.data['success'] == true) {
        final fileUrl = response.data['data']['fileUrl'];

        // Télécharger et ouvrir le PDF
        await _downloadAndOpenPdf(fileUrl);

        if (mounted) {
          Navigator.of(context).pop();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Document généré avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      } else {
        throw Exception(response.data['message'] ?? 'Erreur de génération');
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

  agency_entity.Agency? _resolveSelectedAgency(
    List<agency_entity.Agency>? agencies,
    String? selectedAgencyId,
    String? userAgencyId,
  ) {
    if (agencies == null || agencies.isEmpty) {
      return null;
    }

    if (selectedAgencyId != null && selectedAgencyId.isNotEmpty) {
      for (final agency in agencies) {
        if (agency.id == selectedAgencyId) {
          return agency;
        }
      }
    }

    if (userAgencyId != null && userAgencyId.isNotEmpty) {
      for (final agency in agencies) {
        if (agency.id == userAgencyId) {
          return agency;
        }
      }
    }

    return agencies.first;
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

  Future<void> _downloadAndOpenPdf(String fileUrl) async {
    try {
      final dioService = getIt<DioService>();
      final token = await TokenService.getAccessToken();
      final fileName =
          'document_${widget.property.id}_${DateTime.now().millisecondsSinceEpoch}.pdf';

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
