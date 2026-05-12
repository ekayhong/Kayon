import 'contact_create_step_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/widgets/contact_reference_badge.dart';
import '../../domain/entities/contact.dart';
import '../providers/contact_providers.dart';
import '../../../property/presentation/providers/property_providers.dart';
import '../../../../shared/widgets/phone_input_field.dart';
import '../widgets/horizontal_chips_with_indicators.dart';

class ContactEditPage extends ConsumerStatefulWidget {
  final Contact contact;

  const ContactEditPage({super.key, required this.contact});

  @override
  ConsumerState<ContactEditPage> createState() => _ContactEditPageState();
}

class _ContactEditPageState extends ConsumerState<ContactEditPage>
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

  late TextEditingController firstNameController;
  late TextEditingController lastNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late List<ContactRole> selectedRoles;
  ContactSource? selectedSource;
  PreferredContactMethod? selectedPreferredContactMethod;
  String? selectedLanguage;
  String? selectedTimezone;
  late List<String> tags;
  late int trustScore;

  BuyerProfile? buyerProfile;
  TenantProfile? tenantProfile;
  OwnerProfile? ownerProfile;

  late List<String> linkedPropertyIds;
  late List<String> linkedDealIds;

  String? firstActionNote;
  List<ContactInteraction> interactions = [];

  bool isSaving = false;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _initializeForm();
    _loadContactDetails();
  }

  void _initializeForm() {
    final c = widget.contact;
    firstNameController = TextEditingController(text: c.firstName);
    lastNameController = TextEditingController(text: c.lastName);
    emailController = TextEditingController(text: c.email);
    phoneController = TextEditingController(
      text: c.phoneNumbers.isNotEmpty ? c.phoneNumbers.first : '',
    );
    selectedRoles = List.from(c.roles);
    selectedSource = c.source;
    selectedPreferredContactMethod = c.preferredContactMethod;
    selectedLanguage = c.language;
    selectedTimezone = c.timezone;
    tags = List.from(c.tags);
    trustScore = (c.trustScore ?? 3).clamp(1, 5);
    buyerProfile = c.buyerProfile;
    tenantProfile = c.tenantProfile;
    ownerProfile = c.ownerProfile;
    linkedPropertyIds = List.from(c.linkedPropertyIds);
    linkedDealIds = List.from(c.linkedDealIds);
    firstActionNote = c.notes;
  }

  Future<void> _loadContactDetails() async {
    try {
      final useCase = ref.read(getContactByIdUseCaseProvider);
      final contact = await useCase(widget.contact.id);
      setState(() {
        linkedPropertyIds = List.from(contact.linkedPropertyIds);
        linkedDealIds = List.from(contact.linkedDealIds);
        interactions = List.from(contact.interactions);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
    }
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

  Future<void> _saveContact() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      isSaving = true;
      errorMessage = null;
    });
    try {
      final updatedContact = Contact(
        id: widget.contact.id,
        contactCode: widget.contact.contactCode,
        agencyId: widget.contact.agencyId,
        roles: selectedRoles,
        relationStatus: widget.contact.relationStatus,
        source: selectedSource,
        title: widget.contact.title,
        firstName: firstNameController.text,
        lastName: lastNameController.text,
        email: emailController.text,
        phoneNumbers: phoneController.text.isEmpty
            ? []
            : [phoneController.text],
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
        interactions: widget.contact.interactions,
        matchScore: widget.contact.matchScore,
        heatScore: widget.contact.heatScore,
        lastInteractionDate: widget.contact.lastInteractionDate,
        notes: firstActionNote,
        createdAt: widget.contact.createdAt,
        updatedAt: DateTime.now(),
      );

      final useCase = ref.read(updateContactUseCaseProvider);
      await useCase(widget.contact.id, updatedContact);
      ref.invalidate(contactsProvider);
      ref.read(contactPaginationProvider.notifier).reset();

      for (final propertyId in linkedPropertyIds) {
        ref.invalidate(propertyDetailProvider(propertyId));
      }

      setState(() => isSaving = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Contact modifié avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        isSaving = false;
        errorMessage = 'Erreur lors de la modification : ${e.toString()}';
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
    final colorScheme = Theme.of(context).colorScheme;

    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Modifier le contact')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final contactCode = widget.contact.contactCode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Modifier le contact'),
        leading: Navigator.canPop(context)
            ? IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: () => Navigator.pop(context),
              )
            : null,
        actions: [
          if (contactCode != null && contactCode.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: ContactReferenceBadge(
                reference: contactCode,
                compact: true,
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
            const SizedBox(height: 8),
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
              onPressed: isSaving ? null : _saveContact,
              icon: AnimatedSwitcher(
                duration: const Duration(milliseconds: 180),
                child: Icon(
                  isSaving ? Icons.hourglass_top : Icons.check,
                  key: ValueKey<bool>(isSaving),
                ),
              ),
              label: Text(
                isSaving ? 'Enregistrement...' : 'Enregistrer les modifications',
              ),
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
        contactId: widget.contact.id,
        contactLabel: widget.contact.fullName,
        contactAgencyId: widget.contact.agencyId,
        onDealCreated: () {
          _loadContactDetails();
          ref.invalidate(contactDetailProvider(widget.contact.id));
          ref.invalidate(contactsProvider);
        },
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
        contactId: widget.contact.id,
      ),
    );
  }
}

// ── Shared UI components ──────────────────────────────────────────────────────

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

// ── Step Identité (local copy with edit-safe dropdowns) ───────────────────────

class _StepIdentity extends StatelessWidget {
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
          TextFormField(
            controller: emailController,
            decoration: const InputDecoration(labelText: 'Email *'),
            keyboardType: TextInputType.emailAddress,
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Email obligatoire';
              if (!RegExp(r'^.+@.+\..+').hasMatch(v)) return 'Email invalide';
              return null;
            },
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
            children: availableRoles.map((role) {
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
            }).toList(growable: false),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<ContactSource>(
            initialValue: availableSources.contains(selectedSource)
                ? selectedSource
                : null,
            items: availableSources
                .map((s) => DropdownMenuItem(
                      value: s,
                      child: Text(_sourceLabel(s)),
                    ))
                .toList(),
            onChanged: onSourceChanged,
            decoration: const InputDecoration(labelText: 'Source du contact'),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<PreferredContactMethod>(
            initialValue:
                availableContactMethods.contains(selectedPreferredContactMethod)
                    ? selectedPreferredContactMethod
                    : null,
            items: availableContactMethods
                .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(_contactMethodLabel(m)),
                    ))
                .toList(),
            onChanged: onPreferredContactMethodChanged,
            decoration:
                const InputDecoration(labelText: 'Préférence de contact'),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: availableLanguages.contains(selectedLanguage)
                      ? selectedLanguage
                      : null,
                  items: availableLanguages
                      .map((l) => DropdownMenuItem(
                            value: l,
                            child: Text(l.toUpperCase()),
                          ))
                      .toList(),
                  onChanged: onLanguageChanged,
                  decoration: const InputDecoration(labelText: 'Langue'),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: DropdownButtonFormField<String>(
                  initialValue: availableTimezones.contains(selectedTimezone)
                      ? selectedTimezone
                      : null,
                  items: availableTimezones
                      .map((tz) => DropdownMenuItem(
                            value: tz,
                            child: Text(tz, overflow: TextOverflow.ellipsis),
                          ))
                      .toList(),
                  onChanged: onTimezoneChanged,
                  decoration:
                      const InputDecoration(labelText: 'Fuseau horaire'),
                  isExpanded: true,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Text('Tags', style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          HorizontalChipsWithIndicators(
            children: tagSuggestions.map((tag) {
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
            }).toList(growable: false),
          ),
          const SizedBox(height: 8),
          TextField(
            decoration:
                const InputDecoration(labelText: 'Ajouter un tag libre'),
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
