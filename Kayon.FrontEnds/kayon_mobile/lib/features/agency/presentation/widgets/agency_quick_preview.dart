import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../user/data/models/user_model.dart';
import '../../domain/entities/address.dart';
import '../providers/agency_providers.dart';
import '../../../../core/constants/api_constants.dart';

class AgencyQuickPreview extends ConsumerStatefulWidget {
  final String agencyId;
  final VoidCallback onClose;

  const AgencyQuickPreview({
    super.key,
    required this.agencyId,
    required this.onClose,
  });

  @override
  ConsumerState<AgencyQuickPreview> createState() => _AgencyQuickPreviewState();
}

class _AgencyQuickPreviewState extends ConsumerState<AgencyQuickPreview>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final int _logoCacheBuster = DateTime.now().millisecondsSinceEpoch;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  String? _resolveLogoUrl(String? rawLogoUrl) {
    if (rawLogoUrl == null || rawLogoUrl.trim().isEmpty) return null;
    final trimmed = rawLogoUrl.trim();
    final absoluteUrl =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
        ? trimmed
        : '${ApiConstants.baseUrl.replaceFirst(RegExp(r'/api$'), '')}/${trimmed.replaceFirst(RegExp(r'^/+'), '')}';
    final separator = absoluteUrl.contains('?') ? '&' : '?';
    return '$absoluteUrl${separator}v=$_logoCacheBuster';
  }

  Color _parseColor(String hexColor) {
    try {
      final hex = hexColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return const Color(0xFF3B82F6);
    }
  }

  @override
  Widget build(BuildContext context) {
    final agencyAsync = ref.watch(agencyDetailProvider(widget.agencyId));
    final scheme = Theme.of(context).colorScheme;

    return Container(
      width: 400,
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(left: BorderSide(color: scheme.outlineVariant)),
        boxShadow: [
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.1),
            blurRadius: 8,
            offset: const Offset(-2, 0),
          ),
        ],
      ),
      child: agencyAsync.when(
        data: (agency) => _buildContent(context, agency),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Erreur: $err')),
      ),
    );
  }

  Widget _buildContent(BuildContext context, Agency agency) {
    return Column(
      children: [
        _buildHeader(context, agency),
        TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Infos'),
            Tab(text: 'Utilisateurs'),
            Tab(text: 'Réseaux sociaux'),
          ],
        ),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildInfoTab(context, agency),
              _buildUsersTab(agency),
              _buildSocialTab(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context, Agency agency) {
    final scheme = Theme.of(context).colorScheme;
    final logoUrl = _resolveLogoUrl(agency.logoUrl);
    final brandColor = _parseColor(agency.brandColor);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        border: Border(bottom: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 28,
            backgroundColor: brandColor,
            child: logoUrl != null
                ? ClipOval(
                    child: Image.network(
                      logoUrl,
                      width: 56,
                      height: 56,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Text(
                        agency.legalName.isNotEmpty
                            ? agency.legalName[0].toUpperCase()
                            : '?',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  )
                : Text(
                    agency.legalName.isNotEmpty
                        ? agency.legalName[0].toUpperCase()
                        : '?',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  agency.legalName,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    if (agency.code.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: scheme.primary.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Text(
                          agency.code,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: scheme.primary,
                          ),
                        ),
                      ),
                    if (agency.legalForm != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        agency.legalForm!,
                        style: TextStyle(
                          fontSize: 11,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: widget.onClose,
            tooltip: 'Fermer',
          ),
        ],
      ),
    );
  }

  // ─── Onglet Infos (read-only) ────────────────────────────────────────────

  Widget _buildInfoTab(BuildContext context, Agency agency) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildSection('Informations générales', [
          _buildInfoRow(Icons.business, 'Nom légal', agency.legalName),
          _buildInfoRow(Icons.badge, 'SIREN', agency.businessId),
          _buildInfoRow(Icons.email, 'Email', agency.email),
          _buildInfoRow(Icons.phone, 'Téléphone', agency.phone),
          if (agency.website != null)
            _buildInfoRow(Icons.language, 'Site web', agency.website),
          if (agency.legalForm != null)
            _buildInfoRow(Icons.gavel, 'Forme juridique', agency.legalForm),
        ]),
        const SizedBox(height: 16),
        _buildSection('Adresse', [
          _buildInfoRow(
            Icons.location_on,
            'Adresse',
            _formatAddress(agency.address),
          ),
        ]),
        const SizedBox(height: 16),
        _buildSection('Informations complémentaires', [
          if (agency.managerName != null)
            _buildInfoRow(Icons.person, 'Gérant', agency.managerName),
          if (agency.staffSize != null)
            _buildInfoRow(
              Icons.people,
              'Effectif',
              '${agency.staffSize} personne(s)',
            ),
          if (agency.shareCapital != null)
            _buildInfoRow(
              Icons.euro,
              'Capital social',
              '${agency.shareCapital} €',
            ),
          if (agency.nafApeCode != null)
            _buildInfoRow(Icons.category, 'Code NAF/APE', agency.nafApeCode),
          if (agency.vatIntraCommunity != null)
            _buildInfoRow(
              Icons.receipt,
              'TVA intracommunautaire',
              agency.vatIntraCommunity,
            ),
        ]),
        const SizedBox(height: 16),
        _buildSection('Couleur d\'identification', [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: _parseColor(agency.brandColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  agency.brandColor.toUpperCase(),
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
        ]),
      ],
    );
  }

  Widget _buildSection(String title, List<Widget> children) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
            letterSpacing: 0.5,
          ),
        ),
        const SizedBox(height: 8),
        ...children,
      ],
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String? value) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: scheme.onSurfaceVariant),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  (value == null || value.trim().isEmpty) ? '-' : value,
                  style: TextStyle(fontSize: 13, color: scheme.onSurface),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatAddress(Address address) {
    final parts = [
      if (address.streetNumber?.isNotEmpty == true) address.streetNumber,
      if (address.street?.isNotEmpty == true) address.street,
      if (address.postalCode?.isNotEmpty == true) address.postalCode,
      if (address.city?.isNotEmpty == true) address.city,
    ];
    return parts.isEmpty ? '-' : parts.join(', ');
  }

  // ─── Onglet Utilisateurs (read-only) ─────────────────────────────────────

  Widget _buildUsersTab(Agency agency) {
    final usersAsync = ref.watch(agencyUsersProvider(agency.id));

    return usersAsync.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 40, color: Colors.red),
            const SizedBox(height: 12),
            Text('Erreur: $error', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => ref.refresh(agencyUsersProvider(agency.id)),
              child: const Text('Réessayer'),
            ),
          ],
        ),
      ),
      data: (users) => Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 4),
            child: Row(
              children: [
                Text(
                  '${users.length} utilisateur(s)',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.refresh, size: 20),
                  onPressed: () => ref.refresh(agencyUsersProvider(agency.id)),
                  tooltip: 'Actualiser',
                ),
              ],
            ),
          ),
          Expanded(
            child: users.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.people_outline,
                          size: 48,
                          color: Colors.grey,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'Aucun utilisateur',
                          style: TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: users.length,
                    itemBuilder: (_, index) => _buildUserTile(users[index]),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserTile(User user) {
    final scheme = Theme.of(context).colorScheme;
    final initial = user.firstName.isNotEmpty
        ? user.firstName[0].toUpperCase()
        : '?';
    final hasAvatar =
        user.avatarUrl != null && user.avatarUrl!.trim().isNotEmpty;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      leading: hasAvatar
          ? CircleAvatar(
              backgroundImage: NetworkImage(user.avatarUrl!),
              onBackgroundImageError: (_, _) {},
              backgroundColor: scheme.primaryContainer,
              child: Text(initial),
            )
          : CircleAvatar(
              backgroundColor: user.isActive
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              child: Text(
                initial,
                style: TextStyle(
                  color: user.isActive
                      ? scheme.onPrimaryContainer
                      : scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
      title: Text(
        user.fullName,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 13,
          color: user.isActive ? scheme.onSurface : scheme.onSurfaceVariant,
        ),
      ),
      subtitle: Text(user.email, style: const TextStyle(fontSize: 11)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (user.role != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: _getRoleColor(user.role!).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                user.role!.displayName,
                style: TextStyle(
                  fontSize: 10,
                  color: _getRoleColor(user.role!),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: user.isActive
                  ? Colors.green.withValues(alpha: 0.15)
                  : Colors.grey.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              user.isActive ? 'Actif' : 'Inactif',
              style: TextStyle(
                fontSize: 10,
                color: user.isActive ? Colors.green : Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getRoleColor(UserRole role) {
    switch (role) {
      case UserRole.admin:
        return Colors.purple;
      case UserRole.commercial:
        return Colors.blue;
      case UserRole.secretary:
        return Colors.green;
      case UserRole.none:
        return Colors.grey;
    }
  }

  // ─── Onglet Réseaux sociaux (aperçu read-only) ───────────────────────────

  Widget _buildSocialTab(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.share_outlined,
              size: 48,
              color: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              'Configuration réseaux sociaux',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'La configuration des réseaux sociaux sera disponible prochainement.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                color: scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
