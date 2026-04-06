import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:dio/dio.dart';
import 'dart:io';
import '../../../../core/services/dio_service.dart';
import '../../../../core/services/token_service.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../shared/widgets/image_picker_widget.dart';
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
  final _imagePicker = ImagePicker();

  late TextEditingController _legalNameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _websiteController;

  File? _logoFile;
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
    _currentLogoUrl = widget.agency.logoUrl;
  }

  @override
  void dispose() {
    _legalNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _websiteController.dispose();
    super.dispose();
  }

  Future<void> _pickLogo() async {
    try {
      final XFile? image = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (image != null) {
        setState(() {
          _logoFile = File(image.path);
        });

        // Upload immédiatement
        await _uploadLogo();
      }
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
    if (_logoFile == null) return;

    setState(() {
      _isUploadingLogo = true;
      _errorMessage = null;
    });

    try {
      final dioService = getIt<DioService>();
      final token = await TokenService.getAccessToken();

      // Lire les bytes du fichier
      final bytes = await _logoFile!.readAsBytes();

      // Extraire l'extension et le nom du fichier
      final path = _logoFile!.path;
      final fileName = path.split('/').last.split('\\').last;
      final lastDotIndex = fileName.lastIndexOf('.');
      final extension = lastDotIndex != -1
          ? fileName.substring(lastDotIndex)
          : '.jpg';

      final response = kIsWeb
          ? await _uploadLogoWeb(dioService.client, bytes, extension, token)
          : await _uploadLogoMobile(dioService.client, bytes, extension, token);

      if (response.data is Map && response.data?['logoUrl'] != null) {
        final cacheBuster = DateTime.now().millisecondsSinceEpoch;
        final fallbackLogoEndpoint =
            '${ApiConstants.baseUrl}/agencies/${widget.agency.id}/logo?v=$cacheBuster';

        setState(() {
          _currentLogoUrl =
              (response.data?['logoUrl'] as String?) ?? fallbackLogoEndpoint;
          _logoFile = null;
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

  Future<Response> _uploadLogoWeb(
    Dio dio,
    List<int> bytes,
    String extension,
    String? token,
  ) async {
    // Sur le web, utiliser l'endpoint spécial qui accepte les bytes bruts
    return dio.post(
      '${ApiConstants.baseUrl}/agencies/${widget.agency.id}/logo-raw',
      data: bytes,
      options: Options(
        contentType: _getContentType(extension),
        headers: {if (token != null) 'Authorization': 'Bearer $token'},
      ),
    );
  }

  String _getContentType(String extension) {
    switch (extension.toLowerCase()) {
      case '.png':
        return 'image/png';
      case '.gif':
        return 'image/gif';
      case '.svg':
        return 'image/svg+xml';
      case '.webp':
        return 'image/webp';
      default:
        return 'image/jpeg';
    }
  }

  Future<Response> _uploadLogoMobile(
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
        address: widget.agency.address,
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
                imageUrl: _logoFile == null ? _currentLogoUrl : null,
                imageFile: _logoFile,
                onPickImage: _pickLogo,
                onRemoveImage: _currentLogoUrl != null || _logoFile != null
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
