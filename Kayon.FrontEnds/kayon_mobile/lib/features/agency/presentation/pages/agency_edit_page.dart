import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import '../../../../core/services/dio_service.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../shared/widgets/image_picker_widget.dart';
import '../../data/address_lookup_remote_datasource.dart';
import '../../domain/entities/address.dart';
import '../providers/agency_providers.dart';

class AgencyEditPage extends ConsumerStatefulWidget {
  final Agency agency;

  const AgencyEditPage({super.key, required this.agency});

  @override
  ConsumerState<AgencyEditPage> createState() => _AgencyEditPageState();
}

class _AgencyEditPageState extends ConsumerState<AgencyEditPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _legalNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _websiteController;
  late TextEditingController _addressSearchController;
  late TextEditingController _streetNumberController;
  late TextEditingController _streetController;
  late TextEditingController _postalCodeController;
  late TextEditingController _cityController;
  late TextEditingController _regionController;
  String? _selectedCountry;
  Timer? _addressDebounce;
  List<AddressSuggestion> _addressSuggestions = const [];
  bool _isAddressLoading = false;
  String? _addressLookupError;

  File? _logoFile;
  Uint8List? _logoBytes;
  String? _pickedLogoFileName;
  String? _currentLogoUrl;
  bool _isUploadingLogo = false;
  bool _isSaving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _legalNameController = TextEditingController(text: widget.agency.legalName);
    _emailController = TextEditingController(text: widget.agency.email);
    _phoneController = TextEditingController(text: widget.agency.phone);
    _websiteController = TextEditingController(text: widget.agency.website);
    _addressSearchController = TextEditingController();
    _streetNumberController = TextEditingController(
      text: widget.agency.address.streetNumber,
    );
    _streetController = TextEditingController(
      text: widget.agency.address.street,
    );
    _postalCodeController = TextEditingController(
      text: widget.agency.address.postalCode,
    );
    _cityController = TextEditingController(text: widget.agency.address.city);
    _regionController = TextEditingController(
      text: widget.agency.address.region,
    );
    _selectedCountry = widget.agency.address.country ?? 'France';
    _currentLogoUrl = widget.agency.logoUrl;
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    _addressSearchController.dispose();
    _streetNumberController.dispose();
    _streetController.dispose();
    _postalCodeController.dispose();
    _cityController.dispose();
    _regionController.dispose();
    _addressDebounce?.cancel();
    super.dispose();
  }

  void _onAddressQueryChanged(String value) {
    _addressDebounce?.cancel();

    final query = value.trim();
    if (query.length < 3) {
      setState(() {
        _addressSuggestions = const [];
        _addressLookupError = null;
        _isAddressLoading = false;
      });
      return;
    }

    _addressDebounce = Timer(const Duration(milliseconds: 350), () async {
      setState(() {
        _isAddressLoading = true;
        _addressLookupError = null;
      });

      try {
        final datasource = ref.read(addressLookupDatasourceProvider);
        final suggestions = await datasource.autocomplete(query);
        if (!mounted || _addressSearchController.text.trim() != query) return;

        setState(() {
          _addressSuggestions = suggestions;
          _isAddressLoading = false;
        });
      } catch (_) {
        if (!mounted) return;
        setState(() {
          _addressSuggestions = const [];
          _isAddressLoading = false;
          _addressLookupError =
              'Impossible de recuperer les suggestions d\'adresse';
        });
      }
    });
  }

  void _applyAddressSuggestion(AddressSuggestion suggestion) {
    _addressSearchController.text = suggestion.label;
    _streetNumberController.text = suggestion.streetNumber ?? '';
    _streetController.text = suggestion.street ?? '';
    _postalCodeController.text = suggestion.postalCode ?? '';
    _cityController.text = suggestion.city ?? '';
    _regionController.text = suggestion.region ?? '';

    setState(() {
      _selectedCountry = suggestion.country.isNotEmpty
          ? suggestion.country
          : 'France';
      _addressSuggestions = const [];
      _addressLookupError = null;
    });
  }

  Future<void> _pickLogo() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.image,
        allowMultiple: false,
        withData: true,
      );

      if (result == null || result.files.isEmpty) {
        return;
      }

      final picked = result.files.first;
      if (kIsWeb) {
        if (picked.bytes == null) {
          throw Exception('Web upload requires file bytes.');
        }

        setState(() {
          _logoBytes = picked.bytes;
          _logoFile = null;
          _pickedLogoFileName = picked.name;
        });
      } else {
        if (picked.path != null && picked.path!.isNotEmpty) {
          setState(() {
            _logoFile = File(picked.path!);
            _logoBytes = null;
            _pickedLogoFileName = picked.name;
          });
        } else if (picked.bytes != null) {
          setState(() {
            _logoBytes = picked.bytes;
            _logoFile = null;
            _pickedLogoFileName = picked.name;
          });
        } else {
          throw Exception('Aucun contenu de fichier disponible.');
        }
      }

      // Upload immédiatement
      await _uploadLogo();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _uploadLogo() async {
    if (_logoFile == null && _logoBytes == null) return;

    setState(() {
      _isUploadingLogo = true;
      _errorMessage = null;
    });

    try {
      final dioService = getIt<DioService>();
      final token = await TokenService.getAccessToken();

      // Lire les bytes du fichier (web: memoire, mobile: fichier local)
      final bytes = _logoBytes ?? await _logoFile!.readAsBytes();

      // Extraire l'extension et le nom du fichier
      final path = _logoFile?.path;
      final fileName =
          _pickedLogoFileName ??
          (path != null ? path.split('/').last.split('\\').last : 'logo.jpg');
      final lastDotIndex = fileName.lastIndexOf('.');
      final extension = lastDotIndex != -1
          ? fileName.substring(lastDotIndex)
          : '.jpg';

      final response = await _uploadLogoMultipart(
        dioService.client,
        bytes,
        extension,
        token,
      );

      if (response.data is Map && response.data?['logoUrl'] != null) {
        final cacheBuster = DateTime.now().millisecondsSinceEpoch;
        final fallbackLogoEndpoint =
            '${ApiConstants.baseUrl}/agencies/${widget.agency.id}/logo?v=$cacheBuster';

        setState(() {
          _currentLogoUrl =
              (response.data?['logoUrl'] as String?) ?? fallbackLogoEndpoint;
          _logoFile = null;
          _logoBytes = null;
          _pickedLogoFileName = null;
        });

        // Rafraîchir les données de l'agence
        ref.invalidate(agencyDetailProvider(widget.agency.id));

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Logo mis à jour avec succès'),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur lors de l\'upload: $e';
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() {
        _isUploadingLogo = false;
      });
    }
  }

  Future<Response> _uploadLogoMultipart(
    Dio dio,
    List<int> bytes,
    String extension,
    String? token,
  ) async {
    // Sur mobile/desktop, utiliser FormData avec MultipartFile
    final filename = 'logo$extension';
    final formData = FormData();
    formData.files.add(
      MapEntry('file', MultipartFile.fromBytes(bytes, filename: filename)),
    );

    return dio.post(
      '${ApiConstants.baseUrl}/agencies/${widget.agency.id}/logo',
      data: formData,
      options: Options(
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      ),
    );
  }

  Future<void> _removeLogo() async {
    setState(() {
      _isUploadingLogo = true;
      _errorMessage = null;
    });

    try {
      final dioService = getIt<DioService>();
      final token = await TokenService.getAccessToken();

      await dioService.client.delete(
        '${ApiConstants.baseUrl}/agencies/${widget.agency.id}/logo',
        options: Options(
          headers: token != null ? {'Authorization': 'Bearer $token'} : null,
        ),
      );

      setState(() {
        _logoFile = null;
        _logoBytes = null;
        _pickedLogoFileName = null;
        _currentLogoUrl = null;
      });

      // Rafraîchir les données de l'agence
      ref.invalidate(agencyDetailProvider(widget.agency.id));

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Logo supprimé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() {
        _isUploadingLogo = false;
      });
    }
  }

  Future<void> _saveAgency() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _errorMessage = null;
    });

    try {
      final updatedAgency = Agency(
        id: widget.agency.id,
        code: widget.agency.code, // Préserver le code (readonly)
        legalName: _legalNameController.text.trim(),
        email: _emailController.text.trim(),
        phone: _phoneController.text.trim(),
        address: Address(
          streetNumber: _streetNumberController.text.trim().isEmpty
              ? null
              : _streetNumberController.text.trim(),
          street: _streetController.text.trim().isEmpty
              ? null
              : _streetController.text.trim(),
          postalCode: _postalCodeController.text.trim().isEmpty
              ? null
              : _postalCodeController.text.trim(),
          city: _cityController.text.trim().isEmpty
              ? null
              : _cityController.text.trim(),
          region: _regionController.text.trim().isEmpty
              ? null
              : _regionController.text.trim(),
          country: _selectedCountry,
        ),
        adminId: widget.agency.adminId,
        adminFirstName: widget.agency.adminFirstName,
        adminLastName: widget.agency.adminLastName,
        businessId: widget.agency.businessId,
        establishmentId: widget.agency.establishmentId,
        legalForm: widget.agency.legalForm,
        nafApeCode: widget.agency.nafApeCode,
        creationDate: widget.agency.creationDate,
        shareCapital: widget.agency.shareCapital,
        staffSize: widget.agency.staffSize,
        managerName: widget.agency.managerName,
        website: _websiteController.text.trim().isEmpty
            ? null
            : _websiteController.text.trim(),
        vatIntraCommunity: widget.agency.vatIntraCommunity,
        geographicArea: widget.agency.geographicArea,
        professionalLicense: widget.agency.professionalLicense,
        brandColor: widget.agency.brandColor,
        // Evite d'envoyer un logoUrl stale depuis le snapshot initial.
        logoUrl: null,
      );

      final updateUseCase = ref.read(updateAgencyUsecaseProvider);
      await updateUseCase(updatedAgency);

      // Rafraîchir les données
      ref.invalidate(agencyDetailProvider(widget.agency.id));

      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Agence mise à jour avec succès'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Erreur: $e';
      });
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier l\'agence'),
        actions: [
          if (_isSaving)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else
            TextButton(
              onPressed: _saveAgency,
              child: const Text('Enregistrer'),
            ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Logo
            Center(
              child: ImagePickerWidget(
                imageUrl: (_logoFile == null && _logoBytes == null)
                    ? _currentLogoUrl
                    : null,
                imageFile: kIsWeb ? null : _logoFile,
                imageBytes: _logoBytes,
                onPickImage: _pickLogo,
                onRemoveImage:
                    _currentLogoUrl != null ||
                        _logoFile != null ||
                        _logoBytes != null
                    ? _removeLogo
                    : null,
                label: 'Logo de l\'agence',
                size: 150,
                isLoading: _isUploadingLogo,
              ),
            ),
            const SizedBox(height: 32),

            // Code de l'agence (readonly)
            if (widget.agency.code.isNotEmpty)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    initialValue: widget.agency.code,
                    decoration: InputDecoration(
                      labelText: 'Code Agence',
                      border: const OutlineInputBorder(),
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      prefixIcon: const Icon(Icons.tag),
                    ),
                    readOnly: true,
                    enabled: false,
                  ),
                  const SizedBox(height: 16),
                ],
              ),

            // Nom légal
            TextFormField(
              controller: _legalNameController,
              decoration: const InputDecoration(
                labelText: 'Raison sociale *',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Ce champ est requis';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.emailAddress,
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  if (!value.contains('@')) {
                    return 'Email invalide';
                  }
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Téléphone
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Téléphone',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 16),

            // Site web
            TextFormField(
              controller: _websiteController,
              decoration: const InputDecoration(
                labelText: 'Site web',
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),

            const SizedBox(height: 24),
            Text('Adresse', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 12),
            TextFormField(
              controller: _addressSearchController,
              onChanged: _onAddressQueryChanged,
              decoration: InputDecoration(
                labelText: 'Recherche adresse (BAN)',
                hintText: 'Ex: 12 rue de la Paix, Paris',
                border: const OutlineInputBorder(),
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _isAddressLoading
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      )
                    : null,
              ),
            ),
            if (_addressLookupError != null) ...[
              const SizedBox(height: 8),
              Text(
                _addressLookupError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (_addressSuggestions.isNotEmpty) ...[
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 220),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _addressSuggestions.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final suggestion = _addressSuggestions[index];
                    return ListTile(
                      dense: true,
                      title: Text(suggestion.label),
                      trailing: const Icon(Icons.north_west, size: 18),
                      onTap: () => _applyAddressSuggestion(suggestion),
                    );
                  },
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  flex: 1,
                  child: TextFormField(
                    controller: _streetNumberController,
                    decoration: const InputDecoration(
                      labelText: 'N°',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 3,
                  child: TextFormField(
                    controller: _streetController,
                    decoration: const InputDecoration(
                      labelText: 'Rue',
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
                    controller: _postalCodeController,
                    decoration: const InputDecoration(
                      labelText: 'Code postal',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _cityController,
                    decoration: const InputDecoration(
                      labelText: 'Ville',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _regionController,
              decoration: const InputDecoration(
                labelText: 'Région',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _selectedCountry,
              items: const ['France', 'Belgique', 'Suisse', 'Canada']
                  .map(
                    (country) =>
                        DropdownMenuItem(value: country, child: Text(country)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _selectedCountry = value),
              decoration: const InputDecoration(
                labelText: 'Pays',
                border: OutlineInputBorder(),
              ),
            ),

            if (_errorMessage != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  _errorMessage!,
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Wrapper qui charge une agence par son ID avant d'ouvrir [AgencyEditPage].
/// Utilisé depuis la colonne Actions du DataGrid.
class AgencyEditLoader extends ConsumerWidget {
  final String agencyId;

  const AgencyEditLoader({super.key, required this.agencyId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final agencyAsync = ref.watch(agencyDetailProvider(agencyId));

    return agencyAsync.when(
      loading: () =>
          const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (err, _) => Scaffold(
        appBar: AppBar(title: const Text('Erreur')),
        body: Center(child: Text('Erreur: $err')),
      ),
      data: (agency) => AgencyEditPage(agency: agency),
    );
  }
}
