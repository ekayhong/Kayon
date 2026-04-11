import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/address.dart';
import '../../data/address_lookup_remote_datasource.dart';
import '../../domain/usecases/agency_usecases.dart';
import '../providers/agency_context_provider.dart';
import '../providers/agency_providers.dart';

class AgencyCreatePage extends ConsumerStatefulWidget {
  const AgencyCreatePage({super.key});

  @override
  ConsumerState<AgencyCreatePage> createState() => _AgencyCreatePageState();
}

class _AgencyCreatePageState extends ConsumerState<AgencyCreatePage> {
  int _step = 0;
  final _formKey = GlobalKey<FormState>();
  String? errorMessage;
  final TextEditingController codeController = TextEditingController();
  bool isLoadingCode = true;

  // Step 1: Informations légales
  final TextEditingController legalNameController = TextEditingController();
  final TextEditingController businessIdController = TextEditingController();
  final TextEditingController establishmentIdController =
      TextEditingController();
  String? selectedLegalForm;
  final TextEditingController nafApeCodeController = TextEditingController();
  final TextEditingController shareCapitalController = TextEditingController();
  final TextEditingController managerNameController = TextEditingController();

  // Step 2: Coordonnées
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController websiteController = TextEditingController();
  final TextEditingController addressSearchController = TextEditingController();
  final TextEditingController streetNumberController = TextEditingController();
  final TextEditingController streetController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController regionController = TextEditingController();
  String? selectedCountry;
  Timer? _addressDebounce;
  List<AddressSuggestion> _addressSuggestions = const [];
  bool _isAddressLoading = false;
  String? _addressLookupError;

  // Step 3: Informations complémentaires
  final TextEditingController staffSizeController = TextEditingController();
  final TextEditingController geographicAreaController =
      TextEditingController();
  final TextEditingController licenseNumberController = TextEditingController();
  final TextEditingController issuedByController = TextEditingController();

  // Couleur de l'agence
  Color selectedColor = Color(
    (0xFF000000 |
        (50 + (DateTime.now().millisecond % 180)) << 16 |
        (50 + (DateTime.now().microsecond % 180)) << 8 |
        (50 + (DateTime.now().second % 180))),
  );

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    _reserveAgencyCode();
  }

  @override
  void dispose() {
    codeController.dispose();
    legalNameController.dispose();
    businessIdController.dispose();
    establishmentIdController.dispose();
    nafApeCodeController.dispose();
    shareCapitalController.dispose();
    managerNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    websiteController.dispose();
    addressSearchController.dispose();
    streetNumberController.dispose();
    streetController.dispose();
    postalCodeController.dispose();
    cityController.dispose();
    regionController.dispose();
    _addressDebounce?.cancel();
    staffSizeController.dispose();
    geographicAreaController.dispose();
    licenseNumberController.dispose();
    issuedByController.dispose();
    super.dispose();
  }

  void _nextStep() {
    if (_step == 0 && !_formKey.currentState!.validate()) return;
    if (_step == 1 && !_formKey.currentState!.validate()) return;
    if (_step < 2) setState(() => _step++);
  }

  void _prevStep() {
    if (_step > 0) setState(() => _step--);
  }

  Future<void> _reserveAgencyCode() async {
    setState(() {
      isLoadingCode = true;
      errorMessage = null;
    });

    try {
      final repository = ref.read(agencyRepositoryProvider);
      final reservedCode = await ReserveAgencyCode(repository)();
      if (!mounted) return;
      setState(() {
        codeController.text = reservedCode;
        isLoadingCode = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        isLoadingCode = false;
        errorMessage = 'Erreur lors de la génération du code : ${e.toString()}';
      });
    }
  }

  Future<void> _saveAgency() async {
    if (!_formKey.currentState!.validate()) return;
    if (codeController.text.trim().isEmpty) {
      await _reserveAgencyCode();
      if (codeController.text.trim().isEmpty) {
        return;
      }
    }

    setState(() {
      isSaving = true;
      errorMessage = null;
    });

    try {
      final agency = Agency(
        id: '',
        code: codeController.text.trim(),
        legalName: legalNameController.text.trim(),
        businessId: businessIdController.text.trim().isEmpty
            ? null
            : businessIdController.text.trim(),
        establishmentId: establishmentIdController.text.trim().isEmpty
            ? null
            : establishmentIdController.text.trim(),
        legalForm: selectedLegalForm,
        nafApeCode: nafApeCodeController.text.trim().isEmpty
            ? null
            : nafApeCodeController.text.trim(),
        shareCapital: shareCapitalController.text.trim().isEmpty
            ? null
            : double.tryParse(shareCapitalController.text.trim()),
        managerName: managerNameController.text.trim().isEmpty
            ? null
            : managerNameController.text.trim(),
        email: emailController.text.trim(),
        phone: phoneController.text.trim(),
        website: websiteController.text.trim().isEmpty
            ? null
            : websiteController.text.trim(),
        address: Address(
          streetNumber: streetNumberController.text.trim().isEmpty
              ? null
              : streetNumberController.text.trim(),
          street: streetController.text.trim().isEmpty
              ? null
              : streetController.text.trim(),
          postalCode: postalCodeController.text.trim().isEmpty
              ? null
              : postalCodeController.text.trim(),
          city: cityController.text.trim().isEmpty
              ? null
              : cityController.text.trim(),
          region: regionController.text.trim().isEmpty
              ? null
              : regionController.text.trim(),
          country: selectedCountry,
        ),
        staffSize: staffSizeController.text.trim().isEmpty
            ? null
            : int.tryParse(staffSizeController.text.trim()),
        geographicArea: geographicAreaController.text.trim().isEmpty
            ? null
            : geographicAreaController.text.trim(),
        professionalLicense: licenseNumberController.text.trim().isEmpty
            ? null
            : ProfessionalLicense(
                licenseNumber: licenseNumberController.text.trim(),
                issuedBy: issuedByController.text.trim().isEmpty
                    ? null
                    : issuedByController.text.trim(),
              ),
        brandColor:
            '#${selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
      );

      final repository = ref.read(agencyRepositoryProvider);
      final createdAgency = await CreateAgency(repository)(agency);

      ref.invalidate(agenciesProvider);
      ref.refreshAgencies();
      ref.read(currentAgencyProvider.notifier).selectAgency(createdAgency.id);

      setState(() => isSaving = false);

      if (mounted) {
        // Afficher un dialogue de succès avec le code de l'agence
        _showSuccessDialog(context, createdAgency);
      }
    } catch (e) {
      setState(() {
        isSaving = false;
        errorMessage = 'Erreur lors de la création : ${e.toString()}';
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMessage!), backgroundColor: Colors.red),
        );
      }
    }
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
        if (!mounted || addressSearchController.text.trim() != query) return;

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
    addressSearchController.text = suggestion.label;
    streetNumberController.text = suggestion.streetNumber ?? '';
    streetController.text = suggestion.street ?? '';
    postalCodeController.text = suggestion.postalCode ?? '';
    cityController.text = suggestion.city ?? '';
    regionController.text = suggestion.region ?? '';

    setState(() {
      selectedCountry = suggestion.country.isNotEmpty
          ? suggestion.country
          : 'France';
      _addressSuggestions = const [];
      _addressLookupError = null;
    });
  }

  void _showSuccessDialog(BuildContext context, Agency createdAgency) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('✅ Agence créée avec succès'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 16),
            Text(
              createdAgency.legalName,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            // Afficher le code de l'agence en évidence
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.1),
                border: Border.all(color: Colors.blue, width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                children: [
                  const Text(
                    'Code d\'agence',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    createdAgency.code,
                    style: const TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.blue,
                      letterSpacing: 2.0,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'À utiliser pour les références de biens',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Boutons d'action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  icon: const Icon(Icons.copy),
                  label: const Text('Copier'),
                  onPressed: () async {
                    await Clipboard.setData(
                      ClipboardData(text: createdAgency.code),
                    );
                    if (!context.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Code copié dans le presse-papiers'),
                        duration: Duration(seconds: 2),
                      ),
                    );
                  },
                ),
                ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dialogContext); // Fermer le dialogue
                    Navigator.pop(
                      context,
                      createdAgency,
                    ); // Retourner à l'écran précédent
                  },
                  child: const Text('Terminer'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouvelle agence'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxWidth: isDesktop ? 700 : double.infinity,
          ),
          child: Form(
            key: _formKey,
            child: Stepper(
              type: isDesktop ? StepperType.horizontal : StepperType.vertical,
              currentStep: _step,
              onStepContinue: _step == 2 ? _saveAgency : _nextStep,
              onStepCancel: _prevStep,
              onStepTapped: (step) => setState(() => _step = step),
              controlsBuilder: (context, details) => Padding(
                padding: const EdgeInsets.only(top: 16),
                child: Row(
                  children: [
                    if (_step > 0)
                      TextButton(
                        onPressed: details.onStepCancel,
                        child: const Text('Précédent'),
                      ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: (isSaving || isLoadingCode)
                          ? null
                          : details.onStepContinue,
                      child: Text(
                        _step == 2
                            ? (isSaving ? 'Enregistrement...' : 'Créer')
                            : 'Suivant',
                      ),
                    ),
                  ],
                ),
              ),
              steps: [
                Step(
                  title: const Text('Informations légales'),
                  content: _buildLegalInfoStep(),
                  isActive: _step >= 0,
                ),
                Step(
                  title: const Text('Coordonnées'),
                  content: _buildContactStep(),
                  isActive: _step >= 1,
                ),
                Step(
                  title: const Text('Compléments'),
                  content: _buildAdditionalInfoStep(),
                  isActive: _step >= 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReadonlyCodeField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: codeController,
          readOnly: true,
          enabled: false,
          decoration: InputDecoration(
            labelText: 'Code agence',
            prefixIcon: isLoadingCode
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : const Icon(Icons.tag),
            helperText: 'Attribué automatiquement et non modifiable',
          ),
        ),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildLegalInfoStep() {
    final legalForms = [
      'SARL',
      'SAS',
      'SASU',
      'SA',
      'SNC',
      'Entreprise individuelle',
      'Auto-entrepreneur',
      'Autre',
    ];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildReadonlyCodeField(),
          TextFormField(
            controller: legalNameController,
            decoration: const InputDecoration(
              labelText: 'Nom légal *',
              hintText: 'Ex: Agence Immobilière Dupont',
            ),
            validator: (v) {
              if (_step != 0 && _step != 2) return null;
              return (v == null || v.trim().isEmpty)
                  ? 'Nom légal obligatoire'
                  : null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: businessIdController,
            decoration: const InputDecoration(
              labelText: 'SIREN *',
              hintText: '9 chiffres',
            ),
            keyboardType: TextInputType.number,
            maxLength: 9,
            validator: (v) {
              if (_step != 0 && _step != 2) return null;
              if (v == null || v.trim().isEmpty) {
                return 'SIREN obligatoire';
              }
              if (v.trim().length != 9) {
                return 'Le SIREN doit contenir 9 chiffres';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: establishmentIdController,
            decoration: const InputDecoration(
              labelText: 'SIRET',
              hintText: '14 chiffres',
            ),
            keyboardType: TextInputType.number,
            maxLength: 14,
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedLegalForm,
            items: legalForms
                .map((form) => DropdownMenuItem(value: form, child: Text(form)))
                .toList(),
            onChanged: (value) => setState(() => selectedLegalForm = value),
            decoration: const InputDecoration(labelText: 'Forme juridique'),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: nafApeCodeController,
            decoration: const InputDecoration(
              labelText: 'Code NAF/APE',
              hintText: 'Ex: 6831Z',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: shareCapitalController,
            decoration: const InputDecoration(
              labelText: 'Capital social (€)',
              hintText: 'Ex: 10000',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: managerNameController,
            decoration: const InputDecoration(
              labelText: 'Nom du gérant',
              hintText: 'Ex: Jean Dupont',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactStep() {
    final countries = ['France', 'Belgique', 'Suisse', 'Canada'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: emailController,
            decoration: const InputDecoration(
              labelText: 'Email *',
              hintText: 'contact@agence.fr',
            ),
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (_step < 1) return null;
              if (v == null || v.trim().isEmpty) {
                return 'Email obligatoire';
              }
              if (!RegExp(r'^.+@.+\..+').hasMatch(v)) {
                return 'Email invalide';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: phoneController,
            decoration: const InputDecoration(
              labelText: 'Téléphone *',
              hintText: '+33 1 23 45 67 89',
            ),
            keyboardType: TextInputType.phone,
            validator: (v) {
              if (_step < 1) return null;
              return (v == null || v.trim().isEmpty)
                  ? 'Téléphone obligatoire'
                  : null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: websiteController,
            decoration: const InputDecoration(
              labelText: 'Site web',
              hintText: 'https://www.agence.fr',
            ),
            keyboardType: TextInputType.url,
          ),
          const SizedBox(height: 24),
          Text('Adresse', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 12),
          TextFormField(
            controller: addressSearchController,
            onChanged: _onAddressQueryChanged,
            decoration: InputDecoration(
              labelText: 'Recherche adresse (BAN)',
              hintText: 'Ex: 12 rue de la Paix, Paris',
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
                  controller: streetNumberController,
                  decoration: const InputDecoration(labelText: 'N°'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 3,
                child: TextFormField(
                  controller: streetController,
                  decoration: const InputDecoration(labelText: 'Rue'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: postalCodeController,
                  decoration: const InputDecoration(labelText: 'Code postal'),
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: TextFormField(
                  controller: cityController,
                  decoration: const InputDecoration(labelText: 'Ville'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: regionController,
            decoration: const InputDecoration(labelText: 'Région'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: selectedCountry,
            items: countries
                .map(
                  (country) =>
                      DropdownMenuItem(value: country, child: Text(country)),
                )
                .toList(),
            onChanged: (value) => setState(() => selectedCountry = value),
            decoration: const InputDecoration(labelText: 'Pays'),
          ),
        ],
      ),
    );
  }

  Widget _buildAdditionalInfoStep() {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: staffSizeController,
            decoration: const InputDecoration(
              labelText: 'Nombre d\'employés',
              hintText: 'Ex: 5',
            ),
            keyboardType: TextInputType.number,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: geographicAreaController,
            decoration: const InputDecoration(
              labelText: 'Zone géographique',
              hintText: 'Ex: Île-de-France',
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Couleur d\'identification',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: selectedColor,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.grey[300]!, width: 2),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Couleur: #${selectedColor.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    ElevatedButton.icon(
                      onPressed: () => _showColorPicker(),
                      icon: const Icon(Icons.palette, size: 18),
                      label: const Text('Choisir une couleur'),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(
            'Licence professionnelle',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: licenseNumberController,
            decoration: const InputDecoration(
              labelText: 'Numéro de licence',
              hintText: 'Ex: CPI 7501 2023 000 000 000',
            ),
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: issuedByController,
            decoration: const InputDecoration(
              labelText: 'Délivré par',
              hintText: 'Ex: CCI de Paris',
            ),
          ),
        ],
      ),
    );
  }

  void _showColorPicker() {
    final List<Color> predefinedColors = [
      const Color(0xFFEF4444), // Rouge
      const Color(0xFFF97316), // Orange
      const Color(0xFFF59E0B), // Ambre
      const Color(0xFFEAB308), // Jaune
      const Color(0xFF84CC16), // Lime
      const Color(0xFF22C55E), // Vert
      const Color(0xFF10B981), // Emeraude
      const Color(0xFF14B8A6), // Teal
      const Color(0xFF06B6D4), // Cyan
      const Color(0xFF0EA5E9), // Bleu ciel
      const Color(0xFF3B82F6), // Bleu
      const Color(0xFF6366F1), // Indigo
      const Color(0xFF8B5CF6), // Violet
      const Color(0xFFA855F7), // Pourpre
      const Color(0xFFD946EF), // Fuchsia
      const Color(0xFFEC4899), // Rose
    ];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choisir une couleur'),
        content: SizedBox(
          width: 300,
          child: Wrap(
            spacing: 12,
            runSpacing: 12,
            children: predefinedColors.map((color) {
              final isSelected = color.toARGB32() == selectedColor.toARGB32();
              return GestureDetector(
                onTap: () {
                  setState(() => selectedColor = color);
                  Navigator.pop(context);
                },
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isSelected ? Colors.black : Colors.grey[300]!,
                      width: isSelected ? 3 : 2,
                    ),
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, color: Colors.white)
                      : null,
                ),
              );
            }).toList(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
        ],
      ),
    );
  }
}
