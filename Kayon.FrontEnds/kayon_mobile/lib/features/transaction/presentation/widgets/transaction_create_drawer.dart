import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import '../providers/transaction_providers.dart';
import '../../domain/entities/transaction.dart';
import '../../../property/domain/entities/property.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../contact/domain/entities/contact.dart';
import '../../../user/presentation/providers/profile_providers.dart';

enum _DealContactTarget { all, buyer, tenant }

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

  String? agentId;
  String? notaireId;

  bool isCreating = false;
  List<Map<String, dynamic>> _bienResults = const [];
  List<Map<String, dynamic>> _contactResults = const [];
  _DealContactTarget _contactTarget = _DealContactTarget.all;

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
    }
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

  void _setContactTarget(_DealContactTarget target) {
    if (_contactTarget == target) {
      return;
    }

    setState(() => _contactTarget = target);
    _performSearch(_searchController.text);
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
    final hasResults = bienResults.isNotEmpty || contactResults.isNotEmpty;
    final queryLen = _searchController.text.trim().length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Ciblage contact', style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: const Text('Tous'),
              selected: _contactTarget == _DealContactTarget.all,
              onSelected: (_) => _setContactTarget(_DealContactTarget.all),
            ),
            ChoiceChip(
              label: const Text('Acheteurs'),
              selected: _contactTarget == _DealContactTarget.buyer,
              onSelected: (_) => _setContactTarget(_DealContactTarget.buyer),
            ),
            ChoiceChip(
              label: const Text('Locataires'),
              selected: _contactTarget == _DealContactTarget.tenant,
              onSelected: (_) => _setContactTarget(_DealContactTarget.tenant),
            ),
          ],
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
          decoration: const InputDecoration(
            labelText: 'Recherche unifiée',
            hintText: 'Ex: Appart Plateau, Jean Dupont...',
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
                if (contactResults.isNotEmpty) ...[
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
              'Contact sélectionné: ${selectedContactLabel ?? selectedContactId}',
            ),
            onDeleted: () => setState(() {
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
      final roleTag = _contactRoleTag(contact);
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
    final roles = (contact.roles as List?) ?? const [];
    if (roles.contains(role)) {
      return true;
    }

    switch (role) {
      case ContactRole.buyer:
        return contact.buyerProfile != null;
      case ContactRole.tenant:
        return contact.tenantProfile != null;
      default:
        return false;
    }
  }

  bool _matchesContactTarget(dynamic contact) {
    switch (_contactTarget) {
      case _DealContactTarget.all:
        return true;
      case _DealContactTarget.buyer:
        return _contactHasRole(contact, ContactRole.buyer);
      case _DealContactTarget.tenant:
        return _contactHasRole(contact, ContactRole.tenant);
    }
  }

  String _contactRoleTag(dynamic contact) {
    final isBuyer = _contactHasRole(contact, ContactRole.buyer);
    final isTenant = _contactHasRole(contact, ContactRole.tenant);

    if (isBuyer && isTenant) {
      return 'Acheteur/Locataire';
    }
    if (isBuyer) {
      return 'Acheteur';
    }
    if (isTenant) {
      return 'Locataire';
    }
    return 'Contact';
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

    // Lancer les deux recherches en parallèle, indépendamment l'une de l'autre
    List<Map<String, dynamic>> biens = const [];
    List<Map<String, dynamic>> contacts = const [];

    await Future.wait([
      _searchBiens(
        tokens,
      ).then((r) => biens = r).catchError((_) => <Map<String, dynamic>>[]),
      _searchContacts(
        tokens,
      ).then((r) => contacts = r).catchError((_) => <Map<String, dynamic>>[]),
    ]);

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
      ],
    );
  }

  Widget _buildStep3() {
    return const Column(children: [Text('Agent et notaire auto-assignés')]);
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Type: $transactionType'),
        Text('Prix: ${prixCible.toStringAsFixed(0)}€'),
        Text('Bien: ${selectedBienLabel ?? "Non sélectionné"}'),
        Text('Contact: ${selectedContactLabel ?? "Non sélectionné"}'),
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

      String resolvedAgentPrincipalId = currentUser?.id ?? '';
      String resolvedAgencyId = currentUser?.agencyId ?? '';

      if (selectedBienId != null && selectedBienId!.isNotEmpty) {
        try {
          final selectedProperty = await ref.read(
            propertyDetailProvider(selectedBienId!).future,
          );

          if (selectedProperty.negotiatorUserId.trim().isNotEmpty) {
            resolvedAgentPrincipalId = selectedProperty.negotiatorUserId.trim();
          }

          final propertyAgencyId = _safeText(selectedProperty.agencyId).trim();
          if (propertyAgencyId.isNotEmpty) {
            resolvedAgencyId = propertyAgencyId;
          }
        } catch (_) {
          // Fallback silencieux vers current user si le détail bien n'est pas chargé.
        }
      }

      if (selectedContactId != null && selectedContactId!.isNotEmpty) {
        try {
          final selectedContact = await ref.read(
            contactDetailProvider(selectedContactId!).future,
          );
          final contactAgencyId = _safeText(selectedContact.agencyId).trim();
          selectedContactAgencyId = contactAgencyId;

          if (resolvedAgencyId.isNotEmpty &&
              contactAgencyId.isNotEmpty &&
              resolvedAgencyId != contactAgencyId) {
            throw Exception(
              'Le contact sélectionné n\'est pas dans la même agence que le bien.',
            );
          }

          if (resolvedAgencyId.isEmpty && contactAgencyId.isNotEmpty) {
            resolvedAgencyId = contactAgencyId;
          }
        } catch (e) {
          if (e is Exception) rethrow;
          throw Exception('Impossible de valider l\'agence du contact.');
        }
      }

      if (resolvedAgentPrincipalId.isEmpty) {
        throw Exception(
          'Impossible de déterminer l\'agent principal (négociateur du bien).',
        );
      }

      final transaction = Transaction(
        id: '',
        reference: 'TX-${DateTime.now().millisecondsSinceEpoch}',
        type: transactionType,
        sousType: null,
        statutPipeline: 'Prospect',
        agenceId: resolvedAgencyId,
        agentPrincipalId: resolvedAgentPrincipalId,
        probabiliteSucces: 50,
        dateCreation: DateTime.now(),
        dateCloturePrevue: DateTime.now().add(Duration(days: closingDays)),
        dateClotureReelle: null,
        biensPrincipaux: [
          if (selectedBienId != null && selectedBienId!.isNotEmpty)
            selectedBienId!,
        ],
        contacts: [
          if (selectedContactId != null && selectedContactId!.isNotEmpty)
            TransactionContact(
              contactId: selectedContactId!,
              role: 'Principal',
              principal: true,
              partageCoordonnees: true,
            ),
        ],
        financieres: Financieres(
          prixVenteHT: prixCible,
          prixVenteTTC: prixCible * 1.2,
          commissionsAgence: prixCible * 0.05,
        ),
        notaire: null,
        valeurPipeline: prixCible,
        santeDeal: 'Verte',
        notes: 'Deal créé via wizard',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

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
        Navigator.pop(context);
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
