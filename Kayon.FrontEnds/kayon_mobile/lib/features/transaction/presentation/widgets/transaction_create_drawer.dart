import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../../domain/services/deal_contact_role_validator.dart';
import '../providers/transaction_providers.dart';
import '../../domain/usecases/transaction_usecases.dart';
import '../../../property/domain/entities/property.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../contact/domain/entities/contact.dart';
import '../../../user/presentation/providers/profile_providers.dart';
import 'transaction_create_components.dart';

enum _DealContactTarget { all, buyer, tenant, owner }

enum _DealPrimaryContactRole { buyer, tenant, sellerOwner }

class TransactionCreateDrawer extends ConsumerStatefulWidget {
  const TransactionCreateDrawer({
    super.key,
    this.initialContactId,
    this.initialContactLabel,
    this.initialContactAgencyId,
  });

  final String? initialContactId;
  final String? initialContactLabel;
  final String? initialContactAgencyId;

  @override
  ConsumerState<TransactionCreateDrawer> createState() =>
      _TransactionCreateDrawerState();
}

class _TransactionCreateDrawerState
    extends ConsumerState<TransactionCreateDrawer> {
  static final NumberFormat _priceFormatter = NumberFormat.currency(
    locale: 'fr_FR',
    symbol: '€',
    decimalDigits: 0,
  );

  int _currentStep = 0;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _mandatNumeroController = TextEditingController();
  final TextEditingController _officeNotarialController =
      TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  int _searchRequestId = 0;

  String? selectedBienId;
  String? selectedContactId;
  String? selectedBienLabel;
  String? selectedContactLabel;
  String? selectedBienAgencyId;
  String? selectedContactAgencyId;
  String? mandatType;
  String? mandatNumero;

  String transactionType = 'Vente';
  double prixCible = 0;
  int closingDays = 60;
  int probabiliteSucces = 50;
  String statutPipeline = 'Prospect';

  String? agentId;
  String? notaireId;
  String? notaireLabel;
  DateTime? dateActePrevue;
  bool partageCoordonnees = true;
  bool _lockInitialContact = true;
  String _nextBestAction = 'Appel de qualification';
  Set<_DealPrimaryContactRole> _allowedContactRoles = const {};

  bool isCreating = false;
  List<Map<String, dynamic>> _bienResults = const [];
  List<Map<String, dynamic>> _contactResults = const [];
  _DealContactTarget _contactTarget = _DealContactTarget.all;
  _DealPrimaryContactRole _primaryContactRole = _DealPrimaryContactRole.buyer;

  @override
  void initState() {
    super.initState();

    final initialContactId = (widget.initialContactId ?? '').trim();
    if (initialContactId.isNotEmpty) {
      selectedContactId = initialContactId;
      selectedContactLabel =
          (widget.initialContactLabel ?? '').trim().isNotEmpty
          ? widget.initialContactLabel!.trim()
          : initialContactId;
      selectedContactAgencyId = (widget.initialContactAgencyId ?? '').trim();
      _lockInitialContact = true;

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) {
          return;
        }
        _configureFromInitialContact(initialContactId);
      });
    }
  }

  Future<void> _configureFromInitialContact(String contactId) async {
    try {
      final contact = await ref.read(contactDetailProvider(contactId).future);
      if (!mounted) {
        return;
      }

      final allowed = _resolveAllowedRolesForContact(contact);
      setState(() => _allowedContactRoles = allowed);

      if (DealContactRoleValidator.canBeTenant(contact)) {
        _setPrimaryContactRole(_DealPrimaryContactRole.tenant);
      } else if (DealContactRoleValidator.canBeSellerOwner(contact)) {
        _setPrimaryContactRole(_DealPrimaryContactRole.sellerOwner);
      } else if (DealContactRoleValidator.canBeBuyer(contact)) {
        _setPrimaryContactRole(_DealPrimaryContactRole.buyer);
      }
    } catch (_) {
      // Si le chargement échoue, on garde le rôle par défaut.
    }
  }

  bool get _isFromContactFlow {
    return (widget.initialContactId ?? '').trim().isNotEmpty;
  }

  bool get _isContactLocked {
    if (_isFromContactFlow) {
      return true;
    }
    return _lockInitialContact;
  }

  bool get _hasRequiredDealLinks {
    final hasBien = selectedBienId != null && selectedBienId!.isNotEmpty;
    final hasContact =
        selectedContactId != null && selectedContactId!.isNotEmpty;
    return hasBien && hasContact;
  }

  bool get _hasAgencyMismatch {
    final bienAgencyId = (selectedBienAgencyId ?? '').trim();
    final contactAgencyId = (selectedContactAgencyId ?? '').trim();
    return bienAgencyId.isNotEmpty &&
        contactAgencyId.isNotEmpty &&
        bienAgencyId != contactAgencyId;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _mandatNumeroController.dispose();
    _officeNotarialController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  String _safeText(dynamic value) {
    if (value is String) return value;
    return '';
  }

  List<String> _queryTokens(String query) {
    return query
        .toLowerCase()
        .split(RegExp(r'[^a-z0-9à-ÿ]+'))
        .map((token) => token.trim())
        .where((token) => token.length >= 2)
        .toList(growable: false);
  }

  int _tokenScore(String haystack, List<String> tokens) {
    if (haystack.isEmpty || tokens.isEmpty) {
      return 0;
    }

    var score = 0;
    for (final token in tokens) {
      if (haystack.contains(token)) {
        score += 1;
      }
    }
    return score;
  }

  String _formatPrice(dynamic rawPrice) {
    if (rawPrice is num) {
      return _priceFormatter.format(rawPrice);
    }

    if (rawPrice is String) {
      final normalized = rawPrice
          .replaceAll(RegExp(r'[^0-9,.-]'), '')
          .replaceAll(',', '.');
      final parsed = double.tryParse(normalized);
      if (parsed != null) {
        return _priceFormatter.format(parsed);
      }
    }

    return 'Prix indisponible';
  }

  void _setPrimaryContactRole(_DealPrimaryContactRole role) {
    if (_primaryContactRole == role) {
      return;
    }

    if (_isFromContactFlow &&
        _allowedContactRoles.isNotEmpty &&
        !_allowedContactRoles.contains(role)) {
      final allowedLabels =
          _allowedContactRoles.map(_primaryRoleLabel).toList(growable: false)
            ..sort();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Rôle incompatible avec le contact initial. Rôles autorisés: ${allowedLabels.join(', ')}.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _primaryContactRole = role;
      if (role == _DealPrimaryContactRole.tenant) {
        _contactTarget = _DealContactTarget.tenant;
        transactionType = 'Location';
      } else if (role == _DealPrimaryContactRole.sellerOwner) {
        _contactTarget = _DealContactTarget.owner;
        if (transactionType == 'Location') {
          transactionType = 'Vente';
        }
      } else {
        _contactTarget = _DealContactTarget.buyer;
        if (transactionType == 'Location') {
          transactionType = 'Vente';
        }
      }
    });

    _performSearch(_searchController.text);
  }

  Set<_DealPrimaryContactRole> _resolveAllowedRolesForContact(Contact contact) {
    final allowed = <_DealPrimaryContactRole>{};
    if (DealContactRoleValidator.canBeBuyer(contact)) {
      allowed.add(_DealPrimaryContactRole.buyer);
    }
    if (DealContactRoleValidator.canBeTenant(contact)) {
      allowed.add(_DealPrimaryContactRole.tenant);
    }
    if (DealContactRoleValidator.canBeSellerOwner(contact)) {
      allowed.add(_DealPrimaryContactRole.sellerOwner);
    }
    if (allowed.isEmpty) {
      allowed.add(_DealPrimaryContactRole.buyer);
    }
    return allowed;
  }

  bool _isRoleSelectable(_DealPrimaryContactRole role) {
    if (!_isFromContactFlow || _allowedContactRoles.isEmpty) {
      return true;
    }
    return _allowedContactRoles.contains(role);
  }

  String _primaryRoleLabel(_DealPrimaryContactRole role) {
    switch (role) {
      case _DealPrimaryContactRole.buyer:
        return 'Acquereur';
      case _DealPrimaryContactRole.tenant:
        return 'Locataire';
      case _DealPrimaryContactRole.sellerOwner:
        return 'Vendeur/Proprietaire';
    }
  }

  DealPrimaryRole _toUseCasePrimaryRole(_DealPrimaryContactRole role) {
    switch (role) {
      case _DealPrimaryContactRole.buyer:
        return DealPrimaryRole.buyer;
      case _DealPrimaryContactRole.tenant:
        return DealPrimaryRole.tenant;
      case _DealPrimaryContactRole.sellerOwner:
        return DealPrimaryRole.sellerOwner;
    }
  }

  String _computeStep1Hint() {
    if (_primaryContactRole == _DealPrimaryContactRole.tenant) {
      return 'Selectionne un bien locatif de la meme agence pour lancer le deal.';
    }
    if (_primaryContactRole == _DealPrimaryContactRole.sellerOwner) {
      return 'Selectionne le bien vendeur et qualifie la mission pour ouvrir le deal.';
    }
    return 'Selectionne un bien correspondant au besoin acquereur pour demarrer.';
  }

  String _suggestedNextActionLabel() {
    switch (_primaryContactRole) {
      case _DealPrimaryContactRole.buyer:
        return 'Appel de qualification';
      case _DealPrimaryContactRole.tenant:
        return 'Planifier visite locative';
      case _DealPrimaryContactRole.sellerOwner:
        return 'Lancer estimation vendeur';
    }
  }

  List<String> _nextBestActions() {
    final suggested = _suggestedNextActionLabel();
    final options = <String>{
      suggested,
      'Planifier visite',
      'Préparer offre',
      'Constituer dossier financement',
      'Relance téléphonique',
    };
    return options.toList(growable: false);
  }

  String _roleIncompatibilityReason(_DealPrimaryContactRole role) {
    switch (role) {
      case _DealPrimaryContactRole.buyer:
        return 'Ce contact n\'a pas de profil acquéreur.';
      case _DealPrimaryContactRole.tenant:
        return 'Ce contact n\'a pas de profil locataire.';
      case _DealPrimaryContactRole.sellerOwner:
        return 'Ce contact n\'est pas propriétaire/vendeur.';
    }
  }

  void _selectSearchResult(Map<String, dynamic> result) {
    final isBien = result['type'] == 'bien';

    FocusScope.of(context).unfocus();
    _searchRequestId++;

    if (!isBien) {
      final selectedAgency = (selectedBienAgencyId ?? '').trim();
      final contactAgency = _safeText(result['agencyId']).trim();
      if (selectedAgency.isNotEmpty &&
          contactAgency.isNotEmpty &&
          contactAgency != selectedAgency) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Le contact doit appartenir à la même agence que le bien sélectionné.',
            ),
            backgroundColor: Colors.orange,
          ),
        );
        return;
      }
    }

    var hasClearedContact = false;
    setState(() {
      if (isBien) {
        selectedBienId = _safeText(result['id']);
        selectedBienLabel = _safeText(result['title']);
        selectedBienAgencyId = _safeText(result['agencyId']).trim();

        final currentContactAgency = (selectedContactAgencyId ?? '').trim();
        final currentBienAgency = (selectedBienAgencyId ?? '').trim();
        if (selectedContactId != null &&
            currentContactAgency.isNotEmpty &&
            currentBienAgency.isNotEmpty &&
            currentContactAgency != currentBienAgency) {
          selectedContactId = null;
          selectedContactLabel = null;
          selectedContactAgencyId = null;
          hasClearedContact = true;
        }
      } else {
        selectedContactId = _safeText(result['id']);
        selectedContactLabel = _safeText(result['title']);
        selectedContactAgencyId = _safeText(result['agencyId']).trim();
      }

      _searchController.value = const TextEditingValue();
      _bienResults = const [];
      _contactResults = const [];
    });

    if (hasClearedContact) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le contact sélectionné a été retiré car il ne correspond pas à l\'agence du bien.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final steps = [
      Step(
        title: const Text('Bien + Contact'),
        content: _buildStep1(),
        isActive: _currentStep >= 0,
      ),
      Step(
        title: const Text('Type & Objectifs'),
        content: _buildStep2(),
        isActive: _currentStep >= 1,
      ),
      Step(
        title: const Text('Équipe'),
        content: _buildStep3(),
        isActive: _currentStep >= 2,
      ),
      Step(
        title: const Text('Go Live'),
        content: _buildStep4(),
        isActive: _currentStep >= 3,
      ),
    ];

    final lastStepIndex = steps.length - 1;
    final safeCurrentStep = _currentStep.clamp(0, lastStepIndex);

    if (safeCurrentStep != _currentStep) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _currentStep = safeCurrentStep);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau Deal'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stepper(
        currentStep: safeCurrentStep,
        onStepContinue: safeCurrentStep < lastStepIndex
            ? () => setState(() => _currentStep = safeCurrentStep + 1)
            : _createTransaction,
        onStepCancel: safeCurrentStep > 0
            ? () => setState(() => _currentStep = safeCurrentStep - 1)
            : null,
        controlsBuilder: (context, details) => Padding(
          padding: const EdgeInsets.only(top: 16),
          child: Row(
            children: [
              ElevatedButton(
                onPressed: isCreating
                    ? null
                    : (safeCurrentStep == lastStepIndex &&
                          (!_hasRequiredDealLinks || _hasAgencyMismatch))
                    ? null
                    : details.onStepContinue,
                child: Text(
                  safeCurrentStep == lastStepIndex
                      ? (isCreating ? 'Création...' : 'Créer Deal')
                      : 'Suivant',
                ),
              ),
              if (safeCurrentStep > 0) ...[
                const SizedBox(width: 8),
                TextButton(
                  onPressed: details.onStepCancel,
                  child: const Text('Retour'),
                ),
              ],
            ],
          ),
        ),
        steps: steps,
      ),
    );
  }

  Widget _buildStep1() {
    final bienResults = _bienResults;
    final contactResults = _contactResults;
    final canShowContacts = !_isContactLocked;
    final hasResults =
        bienResults.isNotEmpty ||
        (canShowContacts && contactResults.isNotEmpty);
    final queryLen = _searchController.text.trim().length;
    final disabledRoleLabels =
        _isFromContactFlow && _allowedContactRoles.isNotEmpty
        ? _DealPrimaryContactRole.values
              .where((role) => !_allowedContactRoles.contains(role))
              .map(_primaryRoleLabel)
              .toList(growable: false)
        : const <String>[];
    final roleOptions = [
      DealRoleOption(
        label: 'Acquereur',
        selected: _primaryContactRole == _DealPrimaryContactRole.buyer,
        selectable: _isRoleSelectable(_DealPrimaryContactRole.buyer),
        onSelect: () => _setPrimaryContactRole(_DealPrimaryContactRole.buyer),
        tooltip:
            'Rôle incompatible: ${_roleIncompatibilityReason(_DealPrimaryContactRole.buyer)} Utilise un rôle autorisé.',
      ),
      DealRoleOption(
        label: 'Locataire',
        selected: _primaryContactRole == _DealPrimaryContactRole.tenant,
        selectable: _isRoleSelectable(_DealPrimaryContactRole.tenant),
        onSelect: () => _setPrimaryContactRole(_DealPrimaryContactRole.tenant),
        tooltip:
            'Rôle incompatible: ${_roleIncompatibilityReason(_DealPrimaryContactRole.tenant)} Utilise un rôle autorisé.',
      ),
      DealRoleOption(
        label: 'Vendeur/Proprietaire',
        selected: _primaryContactRole == _DealPrimaryContactRole.sellerOwner,
        selectable: _isRoleSelectable(_DealPrimaryContactRole.sellerOwner),
        onSelect: () =>
            _setPrimaryContactRole(_DealPrimaryContactRole.sellerOwner),
        tooltip:
            'Rôle incompatible: ${_roleIncompatibilityReason(_DealPrimaryContactRole.sellerOwner)} Utilise un rôle autorisé.',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DealRoleSelector(
          title: 'Role du contact dans le deal',
          options: roleOptions,
          disabledSummary: disabledRoleLabels.isEmpty
              ? null
              : 'Rôles indisponibles pour ce contact: ${disabledRoleLabels.join(', ')}.',
          contactFlowInfo: _isFromContactFlow
              ? 'Mode depuis contact: le contact de départ est verrouillé pour garantir la cohérence.'
              : null,
          hint: _computeStep1Hint(),
        ),
        const SizedBox(height: 8),
        if ((selectedBienAgencyId ?? '').trim().isNotEmpty)
          Text(
            'Contacts limités à l\'agence du bien sélectionné.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          decoration: InputDecoration(
            labelText: _isContactLocked
                ? 'Recherche bien'
                : 'Recherche unifiée',
            hintText: _isContactLocked
                ? 'Ex: Appart Plateau, Villa Akanda...'
                : 'Ex: Appart Plateau, Jean Dupont...',
            prefixIcon: Icon(Icons.search),
          ),
          onChanged: _performSearch,
        ),
        if (hasResults) ...[
          const SizedBox(height: 8),
          Container(
            constraints: const BoxConstraints(maxHeight: 280),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.shade300),
              borderRadius: BorderRadius.circular(8),
            ),
            child: ListView(
              shrinkWrap: true,
              children: [
                if (bienResults.isNotEmpty) ...[
                  _buildResultSectionHeader(Icons.home, 'Biens'),
                  ...bienResults.map((r) => _buildResultTile(r)),
                ],
                if (canShowContacts && contactResults.isNotEmpty) ...[
                  _buildResultSectionHeader(Icons.person, 'Contacts'),
                  ...contactResults.map((r) => _buildResultTile(r)),
                ],
              ],
            ),
          ),
        ],
        if (!hasResults && queryLen >= 2)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Aucun résultat pour cette recherche.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        const SizedBox(height: 16),
        if (selectedBienId != null)
          Chip(
            avatar: const Icon(Icons.home, size: 16),
            label: Text(
              'Bien sélectionné: ${selectedBienLabel ?? selectedBienId}',
            ),
            onDeleted: () => setState(() {
              selectedBienId = null;
              selectedBienLabel = null;
              selectedBienAgencyId = null;
            }),
          ),
        if (selectedContactId != null)
          Chip(
            avatar: const Icon(Icons.person, size: 16),
            label: Text(
              'Contact: ${selectedContactLabel ?? selectedContactId} (${_primaryRoleLabel(_primaryContactRole)})',
            ),
            onDeleted: _isContactLocked
                ? null
                : () => setState(() {
                    selectedContactId = null;
                    selectedContactLabel = null;
                    selectedContactAgencyId = null;
                  }),
          ),
        if (_hasAgencyMismatch)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Le contact doit appartenir à la même agence que le bien.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        if (!_hasRequiredDealLinks)
          Text(
            'Bien et contact sont obligatoires pour créer le deal.',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: mandatType,
          decoration: const InputDecoration(labelText: 'Type de mandat'),
          items: ['Exclusif', 'Simple', 'Recherche', 'Delegation']
              .map((type) => DropdownMenuItem(value: type, child: Text(type)))
              .toList(),
          onChanged: (value) => setState(() => mandatType = value),
        ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _searchBiens(List<String> tokens) async {
    final getProperties = ref.read(getPropertiesUseCaseProvider);
    final currentAgencyId = ref.read(currentAgencyProvider);
    final propertiesData = await getProperties(
      page: 1,
      pageSize: 300,
      agencyId: currentAgencyId,
      transactionType: _contactTarget == _DealContactTarget.tenant
          ? TransactionType.rental
          : null,
    );
    final properties = propertiesData['properties'] as List? ?? const [];
    final results = <Map<String, dynamic>>[];
    for (final prop in properties) {
      final title = _safeText(prop.title);
      final city = _safeText(prop.city);
      final postalCode = _safeText(prop.postalCode);
      final propertyType = _safeText(prop.propertyType);
      final score = _tokenScore(
        '$title $city $postalCode $propertyType'.toLowerCase(),
        tokens,
      );
      if (score > 0) {
        results.add({
          'type': 'bien',
          'id': prop.id,
          'title': title,
          'agencyId': _safeText(prop.agencyId).trim(),
          'subtitle':
              '${city.isEmpty ? "Ville inconnue" : city} · ${_formatPrice(prop.price)}',
          'score': score,
        });
      }
    }
    results.sort((a, b) => ((b['score'] as int) - (a['score'] as int)));
    return results.take(5).toList(growable: false);
  }

  Future<List<Map<String, dynamic>>> _searchContacts(
    List<String> tokens,
  ) async {
    final contactsData = await ref.read(contactsProvider.future);
    final contacts = contactsData['contacts'] as List? ?? const [];
    final results = <Map<String, dynamic>>[];
    final requiredAgencyId = (selectedBienAgencyId ?? '').trim();

    for (final contact in contacts) {
      final contactAgencyId = _safeText(contact.agencyId).trim();
      if (requiredAgencyId.isNotEmpty && contactAgencyId != requiredAgencyId) {
        continue;
      }
      if (!_matchesContactTarget(contact)) {
        continue;
      }

      final firstName = _safeText(contact.firstName);
      final lastName = _safeText(contact.lastName);
      final fullName = '$firstName $lastName'.trim();
      final email = _safeText(contact.email);
      final phones = (contact.phoneNumbers as List<String>).join(' ');
      final notes = _safeText(contact.notes);
      final roleTag = DealContactRoleValidator.roleTag(contact);
      final score = _tokenScore(
        '$fullName $email $phones $notes'.toLowerCase(),
        tokens,
      );
      if (score > 0) {
        results.add({
          'type': 'contact',
          'id': contact.id,
          'agencyId': contactAgencyId,
          'title': fullName,
          'subtitle': _buildContactSubtitle(
            email: email,
            phones: phones,
            roleTag: roleTag,
          ),
          'score': score,
        });
      }
    }
    results.sort((a, b) => ((b['score'] as int) - (a['score'] as int)));
    return results.take(5).toList(growable: false);
  }

  bool _contactHasRole(dynamic contact, ContactRole role) {
    if (contact is! Contact) {
      return false;
    }
    return DealContactRoleValidator.hasRole(contact, role);
  }

  bool _matchesContactTarget(dynamic contact) {
    switch (_contactTarget) {
      case _DealContactTarget.all:
        return true;
      case _DealContactTarget.buyer:
        return DealContactRoleValidator.canBeBuyer(contact);
      case _DealContactTarget.tenant:
        return DealContactRoleValidator.canBeTenant(contact);
      case _DealContactTarget.owner:
        return DealContactRoleValidator.canBeSellerOwner(contact);
    }
  }

  String _buildContactSubtitle({
    required String email,
    required String phones,
    required String roleTag,
  }) {
    final details = email.isNotEmpty ? email : phones;
    if (details.isEmpty) {
      return roleTag;
    }
    return '$roleTag · $details';
  }

  void _performSearch(String query) async {
    final trimmedQuery = query.trim();
    final tokens = _queryTokens(trimmedQuery);
    final requestId = ++_searchRequestId;

    if (tokens.isEmpty) {
      setState(() {
        _bienResults = const [];
        _contactResults = const [];
      });
      return;
    }

    // Lancer les recherches en parallèle, tout en évitant les contacts si verrouillés.
    List<Map<String, dynamic>> biens = const [];
    List<Map<String, dynamic>> contacts = const [];

    if (_isContactLocked) {
      await _searchBiens(
        tokens,
      ).then((r) => biens = r).catchError((_) => <Map<String, dynamic>>[]);
    } else {
      await Future.wait([
        _searchBiens(
          tokens,
        ).then((r) => biens = r).catchError((_) => <Map<String, dynamic>>[]),
        _searchContacts(
          tokens,
        ).then((r) => contacts = r).catchError((_) => <Map<String, dynamic>>[]),
      ]);
    }

    if (!mounted || requestId != _searchRequestId) return;
    setState(() {
      _bienResults = biens;
      _contactResults = contacts;
    });
  }

  Widget _buildStep2() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          initialValue: statutPipeline,
          decoration: const InputDecoration(labelText: 'Pipeline initial'),
          items: ['Prospect', 'Visite', 'Offre', 'Compromis']
              .map(
                (stage) => DropdownMenuItem(value: stage, child: Text(stage)),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() => statutPipeline = value);
          },
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: ['Vente', 'Location', 'Viager']
              .map(
                (type) => ChoiceChip(
                  label: Text(type),
                  selected: transactionType == type,
                  onSelected: (selected) {
                    if (selected) setState(() => transactionType = type);
                  },
                ),
              )
              .toList(),
        ),
        const SizedBox(height: 16),
        TextField(
          decoration: const InputDecoration(labelText: 'Prix cible (€)'),
          keyboardType: TextInputType.number,
          onChanged: (value) => prixCible = double.tryParse(value) ?? 0,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _mandatNumeroController,
          decoration: const InputDecoration(
            labelText: 'Numéro de mandat (optionnel)',
          ),
          onChanged: (value) => mandatNumero = value.trim(),
        ),
        const SizedBox(height: 16),
        Text(
          'Probabilité de succès: $probabiliteSucces%',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Slider(
          min: 5,
          max: 95,
          divisions: 18,
          label: '$probabiliteSucces%',
          value: probabiliteSucces.toDouble(),
          onChanged: (value) {
            setState(() => probabiliteSucces = value.round());
          },
        ),
        const SizedBox(height: 8),
        Text(
          'Délai cible avant clôture: $closingDays jours',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        Slider(
          min: 15,
          max: 180,
          divisions: 11,
          label: '$closingDays j',
          value: closingDays.toDouble(),
          onChanged: (value) {
            setState(() => closingDays = value.round());
          },
        ),
      ],
    );
  }

  Widget _buildStep3() {
    final currentUser = ref.watch(currentUserProvider);
    final inferredAgent = (agentId ?? '').trim().isNotEmpty
        ? agentId!
        : (currentUser?.id ?? '-');
    final contactsAsync = ref.watch(contactsProvider);
    final targetAgency = (selectedBienAgencyId ?? selectedContactAgencyId ?? '')
        .trim();

    final List<Contact> notaryContacts = contactsAsync.maybeWhen(
      data: (payload) {
        final rawContacts = payload['contacts'] as List? ?? const [];
        final typedContacts = rawContacts.whereType<Contact>();
        return typedContacts
            .where((contact) {
              final inAgency =
                  targetAgency.isEmpty ||
                  contact.agencyId.trim() == targetAgency;
              return inAgency && _contactHasRole(contact, ContactRole.notary);
            })
            .toList(growable: false);
      },
      orElse: () => const [],
    );

    final suggestedAction = _suggestedNextActionLabel();
    if (_nextBestAction.isEmpty ||
        !_nextBestActions().contains(_nextBestAction)) {
      _nextBestAction = suggestedAction;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.person_pin_circle_outlined),
          title: const Text('Agent principal'),
          subtitle: const Text(
            'Auto-assigné depuis le négociateur du bien (sinon utilisateur courant).',
          ),
          trailing: Text(inferredAgent, style: const TextStyle(fontSize: 12)),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _officeNotarialController,
          decoration: const InputDecoration(
            labelText: 'Office notarial (optionnel)',
          ),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          initialValue: (notaireId ?? '').trim().isEmpty ? null : notaireId,
          decoration: const InputDecoration(
            labelText: 'Notaire (contact agence)',
          ),
          items: [
            const DropdownMenuItem<String>(
              value: '',
              child: Text('Aucun notaire sélectionné'),
            ),
            ...notaryContacts.map(
              (contact) => DropdownMenuItem<String>(
                value: contact.id,
                child: Text(contact.fullName),
              ),
            ),
          ],
          onChanged: (value) {
            final nextValue = (value ?? '').trim();
            if (nextValue.isEmpty) {
              setState(() {
                notaireId = null;
                notaireLabel = null;
              });
              return;
            }

            final selected = notaryContacts
                .where((c) => c.id == nextValue)
                .firstOrNull;
            setState(() {
              notaireId = nextValue;
              notaireLabel = selected?.fullName;
              if ((selected?.title ?? '').trim().isNotEmpty &&
                  _officeNotarialController.text.trim().isEmpty) {
                _officeNotarialController.text = selected!.title!.trim();
              }
            });
          },
        ),
        if (contactsAsync.isLoading)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('Chargement des notaires...'),
          ),
        const SizedBox(height: 8),
        ListTile(
          contentPadding: EdgeInsets.zero,
          leading: const Icon(Icons.event_available_outlined),
          title: Text(
            dateActePrevue == null
                ? 'Date acte prévue (optionnel)'
                : 'Date acte prévue: ${DateFormat('dd/MM/yyyy').format(dateActePrevue!)}',
          ),
          trailing: TextButton(
            onPressed: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: dateActePrevue ?? now,
                firstDate: now.subtract(const Duration(days: 1)),
                lastDate: now.add(const Duration(days: 730)),
              );
              if (picked != null) {
                setState(() => dateActePrevue = picked);
              }
            },
            child: Text(dateActePrevue == null ? 'Choisir' : 'Modifier'),
          ),
        ),
        SwitchListTile.adaptive(
          contentPadding: EdgeInsets.zero,
          title: const Text('Partager les coordonnées du contact'),
          value: partageCoordonnees,
          onChanged: (value) => setState(() => partageCoordonnees = value),
        ),
        DropdownButtonFormField<String>(
          initialValue: _nextBestAction,
          decoration: const InputDecoration(
            labelText: 'Prochaine action recommandée',
          ),
          items: _nextBestActions()
              .map(
                (action) => DropdownMenuItem<String>(
                  value: action,
                  child: Text(action),
                ),
              )
              .toList(),
          onChanged: (value) {
            if (value == null) return;
            setState(() => _nextBestAction = value);
          },
        ),
        TextField(
          controller: _notesController,
          minLines: 2,
          maxLines: 4,
          decoration: const InputDecoration(
            labelText: 'Note de contexte (optionnel)',
            hintText:
                'Ex: priorité haute, relance financement, visite planifiée...',
          ),
        ),
      ],
    );
  }

  Widget _buildResultSectionHeader(IconData icon, String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 2),
      child: Row(
        children: [
          Icon(icon, size: 14, color: Theme.of(context).colorScheme.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResultTile(Map<String, dynamic> result) {
    final isBien = result['type'] == 'bien';
    return ListTile(
      dense: true,
      leading: Icon(isBien ? Icons.home : Icons.person, size: 20),
      title: Text(
        _safeText(result['title']),
        style: const TextStyle(fontSize: 13),
      ),
      subtitle: Text(
        _safeText(result['subtitle']),
        style: const TextStyle(fontSize: 11),
      ),
      trailing: TextButton(
        onPressed: () => _selectSearchResult(result),
        child: const Text('Choisir'),
      ),
      onTap: () => _selectSearchResult(result),
    );
  }

  Widget _buildStep4() {
    final closeTargetDate = DateTime.now().add(Duration(days: closingDays));
    final canCreate = _hasRequiredDealLinks && !_hasAgencyMismatch;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Statut pipeline: $statutPipeline'),
        Text('Type transaction: $transactionType'),
        Text('Rôle contact: ${_primaryRoleLabel(_primaryContactRole)}'),
        Text('Prix cible: ${prixCible.toStringAsFixed(0)}€'),
        Text('Probabilité: $probabiliteSucces%'),
        Text(
          'Clôture cible: ${DateFormat('dd/MM/yyyy').format(closeTargetDate)}',
        ),
        if ((mandatType ?? '').trim().isNotEmpty)
          Text(
            'Mandat: $mandatType ${_mandatNumeroController.text.trim()}'.trim(),
          ),
        const SizedBox(height: 8),
        Text('Bien: ${selectedBienLabel ?? "Non sélectionné"}'),
        Text('Contact: ${selectedContactLabel ?? "Non sélectionné"}'),
        if ((notaireLabel ?? '').trim().isNotEmpty)
          Text('Notaire: ${notaireLabel!.trim()}'),
        if (_officeNotarialController.text.trim().isNotEmpty)
          Text('Office notarial: ${_officeNotarialController.text.trim()}'),
        if (dateActePrevue != null)
          Text(
            'Acte prévu: ${DateFormat('dd/MM/yyyy').format(dateActePrevue!)}',
          ),
        Text('Prochaine action: $_nextBestAction'),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              canCreate ? Icons.check_circle_outline : Icons.error_outline,
              size: 18,
              color: canCreate
                  ? Theme.of(context).colorScheme.primary
                  : Theme.of(context).colorScheme.error,
            ),
            const SizedBox(width: 8),
            Text(
              canCreate
                  ? 'Pré-vérification OK: deal prêt à la création.'
                  : 'Pré-vérification incomplète.',
            ),
          ],
        ),
        if (_hasAgencyMismatch)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Le contact sélectionné doit appartenir à la même agence que le bien.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
        if (!_hasRequiredDealLinks)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              'Impossible de créer le deal tant que le bien et le contact ne sont pas sélectionnés.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.error,
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _createTransaction() async {
    if (!_hasRequiredDealLinks) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bien et contact sont requis pour créer le deal.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (_hasAgencyMismatch) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Le contact doit appartenir à la même agence que le bien sélectionné.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => isCreating = true);

    try {
      final currentUser = ref.read(currentUserProvider);
      final createDealUseCase = ref.read(createDealFromContactUseCaseProvider);

      final notes = _notesController.text.trim().isEmpty
          ? 'Deal créé via wizard. Next action: $_nextBestAction'
          : '${_notesController.text.trim()}\nNext action: $_nextBestAction';

      final request = CreateDealFromContactRequest(
        currentUserId: currentUser?.id ?? '',
        currentAgencyId: currentUser?.agencyId ?? '',
        transactionType: transactionType,
        statutPipeline: statutPipeline,
        primaryRole: _toUseCasePrimaryRole(_primaryContactRole),
        probabiliteSucces: probabiliteSucces,
        prixCible: prixCible,
        closingDays: closingDays,
        selectedBienId: selectedBienId ?? '',
        selectedContactId: selectedContactId ?? '',
        partageCoordonnees: partageCoordonnees,
        notaireId: notaireId,
        officeNotarial: _officeNotarialController.text,
        dateActePrevue: dateActePrevue,
        notes: notes,
        now: DateTime.now(),
        loadPropertyContext: (propertyId) async {
          try {
            final selectedProperty = await ref.read(
              propertyDetailProvider(propertyId).future,
            );
            return DealPropertyContext(
              agencyId: _safeText(selectedProperty.agencyId).trim(),
              negotiatorUserId: selectedProperty.negotiatorUserId.trim(),
            );
          } catch (_) {
            return null;
          }
        },
        loadContactContext: (contactId) async {
          try {
            final selectedContact = await ref.read(
              contactDetailProvider(contactId).future,
            );
            final agencyId = _safeText(selectedContact.agencyId).trim();
            selectedContactAgencyId = agencyId;
            return DealContactContext(
              agencyId: agencyId,
              canBeBuyer: _contactHasRole(selectedContact, ContactRole.buyer),
              canBeTenant: _contactHasRole(selectedContact, ContactRole.tenant),
              canBeSellerOwner: _contactHasRole(
                selectedContact,
                ContactRole.owner,
              ),
            );
          } catch (_) {
            return null;
          }
        },
      );

      final dealResult = await createDealUseCase(request);
      final transaction = dealResult.transaction;

      final createUseCase = ref.read(createTransactionUseCaseProvider);
      await createUseCase(transaction);

      ref.invalidate(transactionsProvider);
      // Rafraîchir le contact concerné pour que linkedDealIds / linkedPropertyIds
      // soient à jour dans les vues (fiche contact, tableau des contacts, etc.)
      if (selectedContactId != null && selectedContactId!.isNotEmpty) {
        ref.invalidate(contactDetailProvider(selectedContactId!));
      }
      ref.invalidate(contactsProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Deal créé'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      setState(() => isCreating = false);
    }
  }
}
