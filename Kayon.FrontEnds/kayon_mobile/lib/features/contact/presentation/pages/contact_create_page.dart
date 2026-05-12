import 'contact_create_step_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/contact.dart';
import '../providers/contact_providers.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../../shared/widgets/phone_input_field.dart';
import '../../../../shared/widgets/agency_warning_widget.dart';
import '../../../../shared/widgets/creation_reference_badge.dart';
import '../widgets/horizontal_chips_with_indicators.dart';

class ContactCreatePage extends ConsumerStatefulWidget {
  const ContactCreatePage({super.key});

  @override
  ConsumerState<ContactCreatePage> createState() => _ContactCreatePageState();
}

class _ContactCreatePageState extends ConsumerState<ContactCreatePage>
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  String? errorMessage;
  late final TabController _tabController;

  static const List<_ContactTabSpec> _tabSpecs = [
    _ContactTabSpec(
      title: 'Identité',
      subtitle: 'Base de contact',
      icon: Icons.person_outline,
      accentColor: Color(0xFF2563EB),
    ),
    _ContactTabSpec(
      title: 'Profil',
      subtitle: 'Préférences',
      icon: Icons.badge_outlined,
      accentColor: Color(0xFF0F766E),
    ),
    _ContactTabSpec(
      title: 'Liaisons',
      subtitle: 'Biens et deals',
      icon: Icons.link_outlined,
      accentColor: Color(0xFFB45309),
    ),
    _ContactTabSpec(
      title: 'Actions',
      subtitle: 'Notes et suivi',
      icon: Icons.notes_outlined,
      accentColor: Color(0xFF7C3AED),
    ),
  ];

  // Step 1: Identité
  final TextEditingController firstNameController = TextEditingController();
  final TextEditingController lastNameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  List<ContactRole> selectedRoles = [];
  ContactSource? selectedSource;
  PreferredContactMethod? selectedPreferredContactMethod;
  String? selectedLanguage;
  String? selectedTimezone;
  List<String> tags = [];
  int trustScore = 3;

  // Step 2: Profil
  BuyerProfile? buyerProfile;
  TenantProfile? tenantProfile;
  OwnerProfile? ownerProfile;

  // Step 3: Liaisons
  List<String> linkedPropertyIds = [];
  List<String> linkedDealIds = [];

  // Step 4: Première action
  String? firstActionNote;
  List<ContactInteraction> interactions = [];

  bool isSaving = false;
  bool _isReservingReference = false;
  String? _reservedContactCode;
  String? _lastReservationAgencyId;
  String? _pendingReservationAgencyId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _reserveContactReferenceIfNeeded();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    firstNameController.dispose();
    lastNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  Future<void> _reserveContactReferenceIfNeeded({String? agencyId}) async {
    final selectedAgencyId = agencyId ?? ref.read(currentAgencyProvider);
    if (selectedAgencyId == null || selectedAgencyId.isEmpty) {
      if (_reservedContactCode != null || _lastReservationAgencyId != null) {
        setState(() {
          _reservedContactCode = null;
          _lastReservationAgencyId = null;
        });
      }
      return;
    }

    if (_lastReservationAgencyId == selectedAgencyId &&
        _reservedContactCode != null &&
        _reservedContactCode!.isNotEmpty) {
      return;
    }

    if (_isReservingReference) {
      _pendingReservationAgencyId = selectedAgencyId;
      return;
    }

    setState(() {
      _isReservingReference = true;
      _lastReservationAgencyId = selectedAgencyId;
    });

    try {
      final code = await ref
          .read(reserveContactReferenceUseCaseProvider)
          .call(agencyId: selectedAgencyId);

      if (!mounted) return;
      setState(() {
        _reservedContactCode = code;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _reservedContactCode = null;
      });
    } finally {
      if (mounted) {
        setState(() {
          _isReservingReference = false;
        });

        final pendingAgencyId = _pendingReservationAgencyId;
        _pendingReservationAgencyId = null;
        if (pendingAgencyId != null &&
            pendingAgencyId != _lastReservationAgencyId) {
          _reserveContactReferenceIfNeeded(agencyId: pendingAgencyId);
        }
      }
    }
  }

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    final currentAgencyId = ref.read(currentAgencyProvider);
    if (currentAgencyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner une agence avant de créer un contact',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
      errorMessage = null;
    });
    try {
      final contact = Contact(
        id: '',
        contactCode: _reservedContactCode,
        agencyId: currentAgencyId,
        roles: selectedRoles,
        relationStatus: RelationStatus.prospect,
        source: selectedSource,
        title: null,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        phoneNumbers: [phoneController.text],
        preferredContactMethod: selectedPreferredContactMethod,
        language: selectedLanguage,
        timezone: selectedTimezone,
        tags: tags,
        trustScore: trustScore,
        buyerProfile: buyerProfile,
        tenantProfile: tenantProfile,
        ownerProfile: ownerProfile,
        linkedPropertyIds: linkedPropertyIds,
        linkedDealIds: linkedDealIds,
        interactions: interactions,
        matchScore: null,
        heatScore: null,
        lastInteractionDate: null,
        notes: firstActionNote,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      final createContact = ref.read(createContactUseCaseProvider);
      await createContact(contact);
      ref.invalidate(contactsProvider);
      ref.read(contactPaginationProvider.notifier).reset();

      for (final propertyId in linkedPropertyIds) {
        ref.invalidate(propertyDetailProvider(propertyId));
      }

      setState(() => isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact créé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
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

  @override
  Widget build(BuildContext context) {
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final colorScheme = Theme.of(context).colorScheme;

    ref.listen(currentAgencyProvider, (previous, next) {
      if (previous != next) {
        _reserveContactReferenceIfNeeded(agencyId: next);
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau contact'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          if (currentAgencyId != null)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: _isReservingReference
                  ? const SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : CreationReferenceBadge(
                      reference: _reservedContactCode ?? 'Référence à générer',
                      label: 'Réf.',
                      icon: Icons.badge_outlined,
                      foregroundColor: colorScheme.primary,
                      borderColor: colorScheme.primary.withValues(alpha: 0.18),
                    ),
            ),
        ],
      ),
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.surface,
              colorScheme.surfaceContainerLowest,
              colorScheme.surface.withValues(alpha: 0.96),
            ],
          ),
        ),
        child: Column(
          children: [
            if (currentAgencyId == null)
              const AgencyWarningWidget(
                message:
                    'Aucune agence sélectionnée. Veuillez sélectionner une agence avant de créer un contact.',
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest.withValues(
                    alpha: 0.55,
                  ),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: colorScheme.outlineVariant),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(18),
                  child: TabBar(
                    controller: _tabController,
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    labelColor: colorScheme.onSurface,
                    unselectedLabelColor: colorScheme.onSurfaceVariant,
                    indicator: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 18,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    indicatorSize: TabBarIndicatorSize.tab,
                    dividerColor: Colors.transparent,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 6),
                    tabs: _tabSpecs
                        .map((spec) => Tab(child: _TabLabel(spec: spec)))
                        .toList(growable: false),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: Form(
                key: _formKey,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildIdentityTab(),
                      _buildProfileTab(),
                      _buildLiaisonsTab(),
                      _buildActionsTab(),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          decoration: BoxDecoration(
            color: colorScheme.surface,
            border: Border(
              top: BorderSide(color: colorScheme.outlineVariant, width: 1),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(54),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
              onPressed: isSaving || currentAgencyId == null
                  ? null
                  : _saveContact,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isSaving ? Icons.hourglass_top : Icons.check,
                  key: ValueKey<bool>(isSaving),
                ),
              ),
              label: Text(isSaving ? 'Enregistrement...' : 'Créer le contact'),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIdentityTab() {
    return _SectionShell(
      spec: _tabSpecs[0],
      child: _StepIdentity(
        firstNameController: firstNameController,
        lastNameController: lastNameController,
        emailController: emailController,
        phoneController: phoneController,
        selectedRoles: selectedRoles,
        onRoleChanged: (roles) => setState(() => selectedRoles = roles),
        selectedSource: selectedSource,
        onSourceChanged: (source) => setState(() => selectedSource = source),
        selectedPreferredContactMethod: selectedPreferredContactMethod,
        onPreferredContactMethodChanged: (method) =>
            setState(() => selectedPreferredContactMethod = method),
        selectedLanguage: selectedLanguage,
        onLanguageChanged: (lang) => setState(() => selectedLanguage = lang),
        selectedTimezone: selectedTimezone,
        onTimezoneChanged: (tz) => setState(() => selectedTimezone = tz),
        tags: tags,
        onTagsChanged: (t) => setState(() => tags = t),
        trustScore: trustScore,
        onTrustScoreChanged: (score) => setState(() => trustScore = score),
        showValidation: true,
      ),
    );
  }

  Widget _buildProfileTab() {
    return _SectionShell(
      spec: _tabSpecs[1],
      child: StepProfile(
        selectedRoles: selectedRoles,
        buyerProfile: buyerProfile,
        onBuyerProfileChanged: (bp) => setState(() => buyerProfile = bp),
        tenantProfile: tenantProfile,
        onTenantProfileChanged: (tp) => setState(() => tenantProfile = tp),
        ownerProfile: ownerProfile,
        onOwnerProfileChanged: (op) => setState(() => ownerProfile = op),
      ),
    );
  }

  Widget _buildLiaisonsTab() {
    return _SectionShell(
      spec: _tabSpecs[2],
      child: StepLiaisons(
        linkedPropertyIds: linkedPropertyIds,
        onLinkedPropertyIdsChanged: (ids) =>
            setState(() => linkedPropertyIds = ids),
        linkedDealIds: linkedDealIds,
        onLinkedDealIdsChanged: (ids) => setState(() => linkedDealIds = ids),
        contactId: null,
        contactLabel: null,
        contactAgencyId: null,
      ),
    );
  }

  Widget _buildActionsTab() {
    return _SectionShell(
      spec: _tabSpecs[3],
      child: StepFirstAction(
        firstActionNote: firstActionNote,
        onFirstActionNoteChanged: (note) =>
            setState(() => firstActionNote = note),
        interactions: interactions,
        onInteractionsChanged: (list) => setState(() => interactions = list),
        contactId: null,
      ),
    );
  }
}

class _ContactTabSpec {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color accentColor;

  const _ContactTabSpec({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accentColor,
  });
}

class _TabLabel extends StatelessWidget {
  final _ContactTabSpec spec;

  const _TabLabel({required this.spec});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: '${spec.title} - ${spec.subtitle}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: spec.accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(7),
              ),
              child: Icon(spec.icon, size: 13, color: spec.accentColor),
            ),
            const SizedBox(width: 8),
            Text(
              spec.title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionShell extends StatelessWidget {
  final _ContactTabSpec spec;
  final Widget child;

  const _SectionShell({required this.spec, required this.child});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: colorScheme.outlineVariant),
        ),
        child: Column(
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(22),
                ),
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    spec.accentColor.withValues(alpha: 0.12),
                    colorScheme.surface,
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: spec.accentColor.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(spec.icon, size: 18, color: spec.accentColor),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          spec.title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          spec.subtitle,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: colorScheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(14),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Step widgets
class _StepIdentity extends StatelessWidget {
  // Placeholders moved to top level
  final TextEditingController firstNameController;
  final TextEditingController lastNameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final List<ContactRole> selectedRoles;
  final Function(List<ContactRole>) onRoleChanged;
  final ContactSource? selectedSource;
  final Function(ContactSource?) onSourceChanged;
  final PreferredContactMethod? selectedPreferredContactMethod;
  final Function(PreferredContactMethod?) onPreferredContactMethodChanged;
  final String? selectedLanguage;
  final Function(String?) onLanguageChanged;
  final String? selectedTimezone;
  final Function(String?) onTimezoneChanged;
  final List<String> tags;
  final Function(List<String>) onTagsChanged;
  final int trustScore;
  final Function(int) onTrustScoreChanged;
  final bool showValidation;

  const _StepIdentity({
    required this.firstNameController,
    required this.lastNameController,
    required this.emailController,
    required this.phoneController,
    required this.selectedRoles,
    required this.onRoleChanged,
    required this.selectedSource,
    required this.onSourceChanged,
    required this.selectedPreferredContactMethod,
    required this.onPreferredContactMethodChanged,
    required this.selectedLanguage,
    required this.onLanguageChanged,
    required this.selectedTimezone,
    required this.onTimezoneChanged,
    required this.tags,
    required this.onTagsChanged,
    required this.trustScore,
    required this.onTrustScoreChanged,
    this.showValidation = false,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final availableRoles = ContactRole.values;
    final availableSources = ContactSource.values;
    final availableContactMethods = PreferredContactMethod.values;
    final availableLanguages = ['fr', 'en'];
    final availableTimezones = ['Europe/Paris', 'America/Montreal', 'UTC'];
    final tagSuggestions = ['VIP', 'Investisseur', 'Flipper', 'Institutionnel'];

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: firstNameController,
                  decoration: const InputDecoration(labelText: 'Prénom *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Prénom obligatoire'
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextFormField(
                  controller: lastNameController,
                  decoration: const InputDecoration(labelText: 'Nom *'),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nom obligatoire'
                      : null,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: emailController,
                  decoration: const InputDecoration(labelText: 'Email *'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    if (v == null || v.trim().isEmpty) {
                      return 'Email obligatoire';
                    }
                    if (!RegExp(r'^.+@.+\..+').hasMatch(v)) {
                      return 'Email invalide';
                    }
                    return null;
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          PhoneInputField(
            controller: phoneController,
            isRequired: true,
            validator: (v) => (v == null || v.trim().isEmpty)
                ? 'Téléphone obligatoire'
                : null,
          ),
          const SizedBox(height: 16),
          Text('Rôle(s)', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          HorizontalChipsWithIndicators(
            children: availableRoles
                .map((role) {
                  final selected = selectedRoles.contains(role);
                  return FilterChip(
                    label: Text(_roleLabel(role)),
                    selected: selected,
                    onSelected: (v) {
                      final newRoles = List<ContactRole>.from(selectedRoles);
                      if (v) {
                        newRoles.add(role);
                      } else {
                        newRoles.remove(role);
                      }
                      onRoleChanged(newRoles);
                    },
                    selectedColor: _roleColor(role).withValues(alpha: 0.2),
                    checkmarkColor: _roleColor(role),
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    side: BorderSide(color: colorScheme.outlineVariant),
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ContactSource>(
            initialValue: selectedSource,
            items: availableSources
                .map(
                  (s) =>
                      DropdownMenuItem(value: s, child: Text(_sourceLabel(s))),
                )
                .toList(),
            onChanged: onSourceChanged,
            decoration: const InputDecoration(labelText: 'Source du contact'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PreferredContactMethod>(
            initialValue: selectedPreferredContactMethod,
            items: availableContactMethods
                .map(
                  (m) => DropdownMenuItem(
                    value: m,
                    child: Text(_contactMethodLabel(m)),
                  ),
                )
                .toList(),
            onChanged: onPreferredContactMethodChanged,
            decoration: const InputDecoration(
              labelText: 'Préférence de contact',
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedLanguage,
                  items: availableLanguages
                      .map(
                        (l) => DropdownMenuItem(
                          value: l,
                          child: Text(l.toUpperCase()),
                        ),
                      )
                      .toList(),
                  onChanged: onLanguageChanged,
                  decoration: const InputDecoration(labelText: 'Langue'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: selectedTimezone,
                  items: availableTimezones
                      .map((tz) => DropdownMenuItem(value: tz, child: Text(tz)))
                      .toList(),
                  onChanged: onTimezoneChanged,
                  decoration: const InputDecoration(
                    labelText: 'Fuseau horaire',
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Tags', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          HorizontalChipsWithIndicators(
            children: tagSuggestions
                .map((tag) {
                  final selected = tags.contains(tag);
                  return FilterChip(
                    label: Text(tag),
                    selected: selected,
                    onSelected: (v) {
                      final newTags = List<String>.from(tags);
                      if (v) {
                        newTags.add(tag);
                      } else {
                        newTags.remove(tag);
                      }
                      onTagsChanged(newTags);
                    },
                    selectedColor: colorScheme.primaryContainer,
                    backgroundColor: colorScheme.surfaceContainerHighest,
                    checkmarkColor: colorScheme.primary,
                    side: BorderSide(color: colorScheme.outlineVariant),
                  );
                })
                .toList(growable: false),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              labelText: 'Ajouter un tag libre',
            ),
            onSubmitted: (val) {
              if (val.isNotEmpty && !tags.contains(val)) {
                final newTags = List<String>.from(tags)..add(val);
                onTagsChanged(newTags);
              }
            },
          ),
          const SizedBox(height: 16),
          Text(
            'Score de confiance',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Row(
            children: [
              Expanded(
                child: Slider(
                  value: trustScore.toDouble(),
                  min: 1,
                  max: 5,
                  divisions: 4,
                  label: trustScore.toString(),
                  onChanged: (v) => onTrustScoreChanged(v.round()),
                ),
              ),
              ...List.generate(
                5,
                (i) => Icon(
                  i < trustScore ? Icons.star : Icons.star_border,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _roleColor(ContactRole role) {
    switch (role) {
      case ContactRole.tenant:
        return Colors.blue;
      case ContactRole.owner:
        return Colors.green;
      case ContactRole.buyer:
        return Colors.orange;
      case ContactRole.seller:
        return Colors.red;
      case ContactRole.investor:
        return Colors.teal;
      case ContactRole.notary:
        return Colors.purple;
      case ContactRole.propertyManager:
        return Colors.indigo;
    }
  }

  String _roleLabel(ContactRole role) {
    switch (role) {
      case ContactRole.owner:
        return 'Propriétaire';
      case ContactRole.buyer:
        return 'Acheteur';
      case ContactRole.tenant:
        return 'Locataire';
      case ContactRole.seller:
        return 'Vendeur';
      case ContactRole.investor:
        return 'Investisseur';
      case ContactRole.notary:
        return 'Notaire';
      case ContactRole.propertyManager:
        return 'Syndic';
    }
  }

  String _sourceLabel(ContactSource s) {
    switch (s) {
      case ContactSource.referenceClient:
        return 'Réf. client';
      case ContactSource.courtier:
        return 'Courtier';
      case ContactSource.portailWeb:
        return 'Portail web';
      case ContactSource.visiteLibre:
        return 'Visite libre';
      case ContactSource.reseauxSociaux:
        return 'Réseaux sociaux';
      case ContactSource.autre:
        return 'Autre';
    }
  }

  String _contactMethodLabel(PreferredContactMethod m) {
    switch (m) {
      case PreferredContactMethod.email:
        return 'Email';
      case PreferredContactMethod.telephone:
        return 'Téléphone';
      case PreferredContactMethod.sms:
        return 'SMS';
      case PreferredContactMethod.whatsApp:
        return 'WhatsApp';
    }
  }
}
