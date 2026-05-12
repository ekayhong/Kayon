import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../user/data/models/user_model.dart';
import '../providers/agency_providers.dart';
import '../providers/agency_users_notifier.dart';

class AgencyUsersPage extends ConsumerStatefulWidget {
  final String agencyId;
  final String agencyName;

  const AgencyUsersPage({
    super.key,
    required this.agencyId,
    required this.agencyName,
  });

  @override
  ConsumerState<AgencyUsersPage> createState() => _AgencyUsersPageState();
}

class _AgencyUsersPageState extends ConsumerState<AgencyUsersPage> {
  final _searchController = TextEditingController();
  String? _searchQuery;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final usersAsync = ref.watch(agencyUsersProvider(widget.agencyId));

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Utilisateurs', style: TextStyle(fontSize: 16)),
            Text(
              widget.agencyName,
              style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Actualiser',
            onPressed: () => ref.refresh(agencyUsersProvider(widget.agencyId)),
          ),
          IconButton(
            icon: const Icon(Icons.person_add_outlined),
            tooltip: 'Ajouter un utilisateur',
            onPressed: () => _showAddUserDialog(context),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Rechercher un utilisateur...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _searchQuery != null
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _searchQuery = null);
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: scheme.outlineVariant),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                filled: true,
                fillColor: scheme.surfaceContainerHighest,
              ),
              onChanged: (v) =>
                  setState(() => _searchQuery = v.isEmpty ? null : v),
            ),
          ),
          Expanded(
            child: usersAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (err, _) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.error_outline,
                        size: 48, color: scheme.error),
                    const SizedBox(height: 12),
                    Text('Erreur: $err', textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: () => ref.refresh(
                          agencyUsersProvider(widget.agencyId)),
                      child: const Text('Réessayer'),
                    ),
                  ],
                ),
              ),
              data: (users) {
                final filtered = _searchQuery == null
                    ? users
                    : users
                        .where((u) =>
                            u.fullName.toLowerCase().contains(
                                _searchQuery!.toLowerCase()) ||
                            u.email.toLowerCase().contains(
                                _searchQuery!.toLowerCase()))
                        .toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.people_outline,
                            size: 48, color: scheme.onSurfaceVariant),
                        const SizedBox(height: 12),
                        Text(
                          _searchQuery != null
                              ? 'Aucun résultat'
                              : 'Aucun utilisateur',
                          style: TextStyle(color: scheme.onSurfaceVariant),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (_, index) =>
                      _buildUserCard(context, filtered[index]),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, User user) {
    final scheme = Theme.of(context).colorScheme;
    final initial = user.firstName.isNotEmpty
        ? user.firstName[0].toUpperCase()
        : '?';

    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundColor: user.isActive
                  ? scheme.primaryContainer
                  : scheme.surfaceContainerHighest,
              backgroundImage: (user.avatarUrl?.isNotEmpty == true)
                  ? NetworkImage(user.avatarUrl!)
                  : null,
              child: (user.avatarUrl?.isNotEmpty != true)
                  ? Text(
                      initial,
                      style: TextStyle(
                        color: user.isActive
                            ? scheme.onPrimaryContainer
                            : scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w700,
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.fullName,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: user.isActive
                          ? scheme.onSurface
                          : scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    user.email,
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      if (user.role != null)
                        _buildBadge(
                          user.role!.displayName,
                          _getRoleColor(user.role!),
                        ),
                      const SizedBox(width: 6),
                      _buildBadge(
                        user.isActive ? 'Actif' : 'Inactif',
                        user.isActive ? Colors.green : Colors.grey,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<_UserAction>(
              icon: Icon(Icons.more_vert, color: scheme.onSurfaceVariant),
              onSelected: (action) => _handleUserAction(context, action, user),
              itemBuilder: (_) => [
                const PopupMenuItem(
                  value: _UserAction.edit,
                  child: Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 18),
                      SizedBox(width: 10),
                      Text('Modifier'),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: _UserAction.toggleActive,
                  child: Row(
                    children: [
                      Icon(
                        user.isActive
                            ? Icons.block_outlined
                            : Icons.check_circle_outline,
                        size: 18,
                      ),
                      const SizedBox(width: 10),
                      Text(user.isActive ? 'Désactiver' : 'Activer'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: _UserAction.delete,
                  child: Row(
                    children: [
                      Icon(Icons.delete_outline, size: 18, color: Colors.red),
                      SizedBox(width: 10),
                      Text('Supprimer',
                          style: TextStyle(color: Colors.red)),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: color,
          fontWeight: FontWeight.w600,
        ),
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

  void _handleUserAction(
      BuildContext context, _UserAction action, User user) {
    switch (action) {
      case _UserAction.edit:
        _showEditUserDialog(context, user);
      case _UserAction.toggleActive:
        _toggleUserActive(user);
      case _UserAction.delete:
        _showDeleteConfirmation(context, user);
    }
  }

  Future<void> _toggleUserActive(User user) async {
    try {
      final notifier = ref.read(
          agencyUsersNotifierProvider.notifier);
      await notifier.updateUser(
        id: user.id,
        firstName: user.firstName,
        lastName: user.lastName,
        email: user.email,
        phoneNumber: user.phoneNumber,
        civility: user.civility,
        role: user.role,
        isActive: !user.isActive,
      );
      ref.invalidate(agencyUsersProvider(widget.agencyId));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _showDeleteConfirmation(BuildContext context, User user) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Supprimer l\'utilisateur'),
        content: Text(
            'Voulez-vous vraiment supprimer ${user.fullName} ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Annuler'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () async {
              Navigator.pop(ctx);
              try {
                final notifier = ref.read(
                    agencyUsersNotifierProvider.notifier);
                await notifier.deleteUser(user.id);
                ref.invalidate(agencyUsersProvider(widget.agencyId));
              } catch (e) {
                if (mounted) {
                  // ignore: use_build_context_synchronously
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                        content: Text('Erreur: $e'),
                        backgroundColor: Colors.red),
                  );
                }
              }
            },
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );
  }

  void _showAddUserDialog(BuildContext context) {
    _showUserFormDialog(context, null);
  }

  void _showEditUserDialog(BuildContext context, User user) {
    _showUserFormDialog(context, user);
  }

  void _showUserFormDialog(BuildContext context, User? existing) {
    showDialog(
      context: context,
      builder: (ctx) => _UserFormDialog(
        agencyId: widget.agencyId,
        existing: existing,
        onSaved: () {
          ref.invalidate(agencyUsersProvider(widget.agencyId));
        },
      ),
    );
  }
}

enum _UserAction { edit, toggleActive, delete }

// ─── Formulaire ajout/édition utilisateur ────────────────────────────────────

class _UserFormDialog extends ConsumerStatefulWidget {
  final String agencyId;
  final User? existing;
  final VoidCallback onSaved;

  const _UserFormDialog({
    required this.agencyId,
    required this.existing,
    required this.onSaved,
  });

  @override
  ConsumerState<_UserFormDialog> createState() => _UserFormDialogState();
}

class _UserFormDialogState extends ConsumerState<_UserFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _firstNameCtrl;
  late final TextEditingController _lastNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _phoneCtrl;
  Civility _civility = Civility.mr;
  UserRole _role = UserRole.commercial;
  bool _isActive = true;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final u = widget.existing;
    _firstNameCtrl = TextEditingController(text: u?.firstName ?? '');
    _lastNameCtrl = TextEditingController(text: u?.lastName ?? '');
    _emailCtrl = TextEditingController(text: u?.email ?? '');
    _phoneCtrl = TextEditingController(text: u?.phoneNumber ?? '');
    if (u != null) {
      _civility = u.civility;
      _role = u.role ?? UserRole.commercial;
      _isActive = u.isActive;
    }
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.existing != null;

    return AlertDialog(
      title: Text(isEdit ? 'Modifier l\'utilisateur' : 'Ajouter un utilisateur'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<Civility>(
                  initialValue: _civility,
                  decoration: const InputDecoration(labelText: 'Civilité'),
                  items: Civility.values
                      .map((c) => DropdownMenuItem(
                            value: c,
                            child: Text(c.name),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _civility = v!),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _firstNameCtrl,
                  decoration: const InputDecoration(labelText: 'Prénom *'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Obligatoire' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _lastNameCtrl,
                  decoration: const InputDecoration(labelText: 'Nom *'),
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Obligatoire' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email *'),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      (v == null || v.isEmpty) ? 'Obligatoire' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Téléphone'),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<UserRole>(
                  initialValue: _role,
                  decoration: const InputDecoration(labelText: 'Rôle *'),
                  items: UserRole.values
                      .where((r) => r != UserRole.none && r != UserRole.admin)
                      .map((r) => DropdownMenuItem(
                            value: r,
                            child: Text(r.displayName),
                          ))
                      .toList(),
                  onChanged: (v) => setState(() => _role = v!),
                ),
                const SizedBox(height: 12),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Actif'),
                  value: _isActive,
                  onChanged: (v) => setState(() => _isActive = v),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(isEdit ? 'Enregistrer' : 'Ajouter'),
        ),
      ],
    );
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    try {
      final notifier = ref.read(
          agencyUsersNotifierProvider.notifier);

      if (widget.existing == null) {
        await notifier.createUser(
          agencyId: widget.agencyId,
          firstName: _firstNameCtrl.text.trim(),
          lastName: _lastNameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim().isEmpty
              ? null
              : _phoneCtrl.text.trim(),
          civility: _civility,
          role: _role,
          isActive: _isActive,
        );
      } else {
        await notifier.updateUser(
          id: widget.existing!.id,
          firstName: _firstNameCtrl.text.trim(),
          lastName: _lastNameCtrl.text.trim(),
          email: _emailCtrl.text.trim(),
          phoneNumber: _phoneCtrl.text.trim().isEmpty
              ? null
              : _phoneCtrl.text.trim(),
          civility: _civility,
          role: _role,
          isActive: _isActive,
        );
      }

      if (mounted) {
        Navigator.pop(context);
        widget.onSaved();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $e'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }
}
