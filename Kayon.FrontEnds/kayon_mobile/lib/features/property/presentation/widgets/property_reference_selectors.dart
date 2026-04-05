import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../contact/domain/entities/contact.dart';
import '../../../contact/presentation/providers/contact_providers.dart';
import '../../../agency/presentation/providers/agency_providers.dart';
import '../../../user/data/models/user_model.dart';

class ContactReferenceDropdown extends ConsumerWidget {
  final String label;
  final String? agencyId;
  final ContactRole? role;
  final TextEditingController controller;
  final String? helperText;
  final ValueChanged<Contact?>? onChanged;

  const ContactReferenceDropdown({
    super.key,
    required this.label,
    required this.agencyId,
    required this.controller,
    this.role,
    this.helperText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = agencyId;
    if (id == null || id.isEmpty) {
      return TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText:
              helperText ?? 'Selectionnez une agence pour charger les contacts',
        ),
      );
    }

    final contactsAsync = ref.watch(
      contactsByAgencyAndRoleProvider(
        ContactFilterParams(agencyId: id, role: role),
      ),
    );

    return contactsAsync.when(
      data: (contacts) {
        final current = contacts.any((c) => c.id == controller.text)
            ? controller.text
            : null;

        return DropdownButtonFormField<String>(
          initialValue: current,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            helperText: helperText,
          ),
          items: [
            const DropdownMenuItem<String>(value: '', child: Text('Aucun')),
            ...contacts.map(
              (contact) => DropdownMenuItem<String>(
                value: contact.id,
                child: Text('${contact.fullName} - ${contact.email}'),
              ),
            ),
          ],
          onChanged: (value) {
            controller.text = value == null || value.isEmpty ? '' : value;
            if (onChanged != null) {
              Contact? selectedContact;
              if (value != null && value.isNotEmpty) {
                for (final contact in contacts) {
                  if (contact.id == value) {
                    selectedContact = contact;
                    break;
                  }
                }
              }
              onChanged!(selectedContact);
            }
          },
        );
      },
      loading: () => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: helperText,
          suffixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
      error: (_, _) => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: helperText ?? 'Impossible de charger les contacts',
        ),
      ),
    );
  }
}

class MultiContactReferenceSelector extends ConsumerWidget {
  final String label;
  final String? agencyId;
  final ContactRole? role;
  final TextEditingController controller;

  const MultiContactReferenceSelector({
    super.key,
    required this.label,
    required this.agencyId,
    required this.controller,
    this.role,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = agencyId;
    if (id == null || id.isEmpty) {
      return TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: 'Selectionnez une agence pour charger les contacts',
        ),
      );
    }

    final contactsAsync = ref.watch(
      contactsByAgencyAndRoleProvider(
        ContactFilterParams(agencyId: id, role: role),
      ),
    );

    return contactsAsync.when(
      data: (contacts) {
        final selectedIds = controller.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toSet();
        final selectedNames = contacts
            .where((c) => selectedIds.contains(c.id))
            .map((c) => c.fullName)
            .toList();

        return InkWell(
          onTap: () async {
            final result = await showDialog<Set<String>>(
              context: context,
              builder: (ctx) => _MultiContactDialog(
                title: label,
                contacts: contacts,
                initialSelectedIds: selectedIds,
              ),
            );

            if (result != null) {
              controller.text = result.join(', ');
            }
          },
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              helperText: 'Touchez pour selectionner plusieurs contacts',
            ),
            child: Text(
              selectedNames.isEmpty
                  ? 'Aucun selectionne'
                  : selectedNames.join(', '),
            ),
          ),
        );
      },
      loading: () => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
      error: (_, _) => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: 'Impossible de charger les contacts',
        ),
      ),
    );
  }
}

class AgencyUserIdentifierDropdown extends ConsumerWidget {
  final String label;
  final String? agencyId;
  final TextEditingController controller;

  const AgencyUserIdentifierDropdown({
    super.key,
    required this.label,
    required this.agencyId,
    required this.controller,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = agencyId;
    if (id == null || id.isEmpty) {
      return TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: 'Selectionnez une agence pour charger les utilisateurs',
        ),
      );
    }

    final usersAsync = ref.watch(agencyUsersProvider(id));

    return usersAsync.when(
      data: (users) {
        final activeUsers = users.where((u) => u.isActive).toList();
        final selectableUsers = activeUsers
            .where((u) => int.tryParse(u.id) != null)
            .toList();

        if (selectableUsers.isEmpty) {
          return TextFormField(
            controller: controller,
            readOnly: true,
            decoration: InputDecoration(
              labelText: label,
              border: const OutlineInputBorder(),
              helperText: activeUsers.isEmpty
                  ? 'Aucun utilisateur actif dans cette agence'
                  : 'Aucun identifiant numerique exploitable',
            ),
          );
        }

        final current = selectableUsers.any((u) => u.id == controller.text)
            ? controller.text
            : null;

        return DropdownButtonFormField<String>(
          initialValue: current,
          isExpanded: true,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          items: [
            const DropdownMenuItem<String>(value: '', child: Text('Aucun')),
            ...selectableUsers.map(
              (u) => DropdownMenuItem<String>(
                value: u.id,
                child: Text(_userLabel(u)),
              ),
            ),
          ],
          onChanged: (value) {
            controller.text = value == null || value.isEmpty ? '' : value;
          },
        );
      },
      loading: () => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Padding(
            padding: EdgeInsets.all(12),
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
      error: (_, _) => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          helperText: 'Impossible de charger les utilisateurs',
        ),
      ),
    );
  }

  String _userLabel(User user) {
    final role = user.role?.displayName ?? 'Role non defini';
    return '${user.fullName} - $role';
  }
}

/// Dropdown for selecting a Commercial user from an agency
class CommercialUserDropdown extends ConsumerWidget {
  final String label;
  final String? agencyId;
  final TextEditingController controller;

  const CommercialUserDropdown({
    super.key,
    required this.label,
    required this.agencyId,
    required this.controller,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = agencyId;
    if (id == null || id.isEmpty) {
      return TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          hintText: 'Sélectionnez d\'abord une agence',
        ),
      );
    }

    final usersAsync = ref.watch(agencyUsersProvider(id));

    return usersAsync.when(
      data: (users) {
        // Filter for Commercial and Administrator role users
        final commercialUsers = users
            .where(
              (u) =>
                  (u.role == UserRole.commercial || u.role == UserRole.admin) &&
                  u.isActive,
            )
            .toList();

        return DropdownButtonFormField<String>(
          initialValue: controller.text.isEmpty ? null : controller.text,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
          ),
          hint: Text(
            commercialUsers.isEmpty
                ? 'Aucun commercial disponible'
                : 'Sélectionnez un commercial',
          ),
          items: commercialUsers.map((user) {
            return DropdownMenuItem<String>(
              value: user.id,
              child: Text('${user.fullName} (${user.email})'),
            );
          }).toList(),
          onChanged: (value) {
            if (value != null) {
              controller.text = value;
            }
          },
        );
      },
      loading: () => TextFormField(
        controller: controller,
        readOnly: true,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const SizedBox(
            width: 20,
            height: 20,
            child: Padding(
              padding: EdgeInsets.all(12.0),
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
        ),
      ),
      error: (err, stack) => TextFormField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          errorText: 'Erreur: $err',
        ),
      ),
    );
  }
}

class _MultiContactDialog extends StatefulWidget {
  final String title;
  final List<Contact> contacts;
  final Set<String> initialSelectedIds;

  const _MultiContactDialog({
    required this.title,
    required this.contacts,
    required this.initialSelectedIds,
  });

  @override
  State<_MultiContactDialog> createState() => _MultiContactDialogState();
}

class _MultiContactDialogState extends State<_MultiContactDialog> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = Set<String>.from(widget.initialSelectedIds);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SizedBox(
        width: 560,
        child: ListView(
          shrinkWrap: true,
          children: widget.contacts
              .map(
                (c) => CheckboxListTile(
                  value: _selected.contains(c.id),
                  title: Text(c.fullName),
                  subtitle: Text(c.email),
                  onChanged: (checked) {
                    setState(() {
                      if (checked == true) {
                        _selected.add(c.id);
                      } else {
                        _selected.remove(c.id);
                      }
                    });
                  },
                ),
              )
              .toList(),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Annuler'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, _selected),
          child: const Text('Valider'),
        ),
      ],
    );
  }
}
