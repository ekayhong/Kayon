import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';
import '../../domain/entities/contact.dart';
import '../../../../shared/widgets/actions_column_widget.dart';
import '../../../../shared/widgets/agency_identity_badge.dart';

class ContactDataSource extends DataGridSource {
  ContactDataSource({
    required List<Contact> contacts,
    required this.onContactTap,
    required this.selectedContactIds,
    required this.onSelectionChanged,
    required this.colorScheme,
    this.agencyNamesById = const <String, String>{},
    this.agencyBrandColorsById = const <String, String>{},
    this.onEdit,
    this.onArchive,
  }) {
    _contacts = contacts;
    _buildDataGridRows();
  }

  List<Contact> _contacts = [];
  List<DataGridRow> _dataGridRows = [];
  final Function(Contact)? onContactTap;
  final Set<String> selectedContactIds;
  final Function(Set<String>)? onSelectionChanged;
  final ColorScheme colorScheme;
  Map<String, String> agencyNamesById;
  Map<String, String> agencyBrandColorsById;
  final Function(Contact)? onEdit;
  final Function(Contact)? onArchive;

  void _buildDataGridRows() {
    _dataGridRows = _contacts
        .map<DataGridRow>(
          (contact) => DataGridRow(
            cells: [
              DataGridCell<bool>(
                columnName: 'selected',
                value: selectedContactIds.contains(contact.id),
              ),
              DataGridCell<String>(
                columnName: 'fullName',
                value: contact.fullName,
              ),
              DataGridCell<String>(
                columnName: 'roles',
                value: contact.roles.map((r) => _getRoleLabel(r)).join(', '),
              ),
              DataGridCell<String>(
                columnName: 'relationStatus',
                value: _getRelationStatusLabel(contact.relationStatus),
              ),
              DataGridCell<String>(
                columnName: 'phone',
                value: contact.phoneNumbers.isNotEmpty
                    ? contact.phoneNumbers.first
                    : '',
              ),
              DataGridCell<String>(columnName: 'email', value: contact.email),
              DataGridCell<String>(
                columnName: 'agency',
                value: contact.agencyId,
              ),
              DataGridCell<double>(
                columnName: 'heatScore',
                value: contact.heatScore ?? 0.0,
              ),
              DataGridCell<double>(
                columnName: 'matchScore',
                value: contact.matchScore ?? 0.0,
              ),
              DataGridCell<String>(
                columnName: 'lastInteractionDate',
                value: contact.lastInteractionDate != null
                    ? _formatDate(contact.lastInteractionDate!)
                    : '-',
              ),
              DataGridCell<String>(
                columnName: 'source',
                value: contact.source != null
                    ? _getSourceLabel(contact.source!)
                    : '-',
              ),
              DataGridCell<String>(
                columnName: 'preferredContactMethod',
                value: contact.preferredContactMethod != null
                    ? _getContactMethodLabel(contact.preferredContactMethod!)
                    : '-',
              ),
              DataGridCell<String>(
                columnName: 'tagsCount',
                value: contact.tags.length.toString(),
              ),
              DataGridCell<String>(
                columnName: 'trustScore',
                value: contact.trustScore?.toString() ?? '-',
              ),
              DataGridCell<String>(
                columnName: 'createdAt',
                value: _formatDate(contact.createdAt),
              ),
              DataGridCell<String>(
                columnName: 'updatedAt',
                value: _formatDate(contact.updatedAt),
              ),
              DataGridCell<int>(
                columnName: 'properties',
                value: contact.linkedPropertyIds.length,
              ),
              DataGridCell<int>(
                columnName: 'deals',
                value: contact.linkedDealIds.length,
              ),
              DataGridCell<Contact>(columnName: 'actions', value: contact),
            ],
          ),
        )
        .toList();
  }

  @override
  List<DataGridRow> get rows => _dataGridRows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    final isSelected = row.getCells()[0].value as bool;
    final index = _dataGridRows.indexOf(row);
    final contact = _contacts[index];

    return DataGridRowAdapter(
      color: isSelected
          ? colorScheme.primary.withValues(alpha: 0.12)
          : (index % 2 == 0
                ? colorScheme.surface
                : colorScheme.surfaceContainerHighest),
      cells: row.getCells().map<Widget>((cell) {
        if (cell.columnName == 'selected') {
          return Container(
            alignment: Alignment.center,
            child: Checkbox(
              value: cell.value as bool,
              onChanged: (value) {
                _toggleSelection(contact.id);
              },
            ),
          );
        }

        if (cell.columnName == 'heatScore' || cell.columnName == 'matchScore') {
          final score = cell.value as double;
          return Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(8.0),
            child: _buildScoreIndicator(score),
          );
        }

        if (cell.columnName == 'fullName') {
          final agencyColor = _resolveAgencyColor(contact.agencyId);
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Container(
                  width: 4,
                  height: 28,
                  decoration: BoxDecoration(
                    color: agencyColor,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    cell.value.toString(),
                    style: TextStyle(
                      color: colorScheme.onSurface,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          );
        }

        if (cell.columnName == 'agency') {
          final agencyId = cell.value.toString();
          final agencyLabel = agencyNamesById[agencyId] ?? agencyId;
          final agencyColor = _resolveAgencyColor(agencyId);
          return Container(
            alignment: Alignment.centerLeft,
            padding: const EdgeInsets.all(8.0),
            child: AgencyIdentityBadge(
              label: agencyLabel,
              color: agencyColor,
              compact: true,
              maxWidth: 160,
            ),
          );
        }

        if (cell.columnName == 'actions') {
          final contact = cell.value as Contact;
          return ActionsColumnBuilder.buildCell(
            onEdit: onEdit != null ? () => onEdit!(contact) : null,
            onArchive: onArchive != null ? () => onArchive!(contact) : null,
            isCompact: false,
          );
        }

        return Container(
          alignment:
              cell.columnName == 'properties' ||
                  cell.columnName == 'deals' ||
                  cell.columnName == 'trustScore' ||
                  cell.columnName == 'tagsCount'
              ? Alignment.centerRight
              : Alignment.centerLeft,
          padding: const EdgeInsets.all(8.0),
          child: Text(
            cell.value.toString(),
            style: TextStyle(
              color: colorScheme.onSurface,
              fontWeight: cell.columnName == 'fullName'
                  ? FontWeight.bold
                  : null,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
    );
  }

  void _toggleSelection(String contactId) {
    final newSelection = Set<String>.from(selectedContactIds);
    if (newSelection.contains(contactId)) {
      newSelection.remove(contactId);
    } else {
      newSelection.add(contactId);
    }
    onSelectionChanged?.call(newSelection);
  }

  Widget _buildScoreIndicator(double score) {
    final isDark = colorScheme.brightness == Brightness.dark;
    Color color;
    if (score >= 70) {
      color = isDark ? const Color(0xFF34D399) : Colors.green;
    } else if (score >= 40) {
      color = isDark ? const Color(0xFFFBBF24) : Colors.orange;
    } else {
      color = isDark ? const Color(0xFFF87171) : Colors.red;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1),
      ),
      child: Text(
        '${score.toInt()}%',
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  String _getRoleLabel(ContactRole role) {
    switch (role) {
      case ContactRole.tenant:
        return 'Locataire';
      case ContactRole.owner:
        return 'Propriétaire';
      case ContactRole.buyer:
        return 'Acheteur';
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

  String _getRelationStatusLabel(RelationStatus status) {
    switch (status) {
      case RelationStatus.prospect:
        return 'Prospect';
      case RelationStatus.enNegociation:
        return 'En négociation';
      case RelationStatus.clientActif:
        return 'Client actif';
      case RelationStatus.clientRecurrent:
        return 'Client récurrent';
      case RelationStatus.inactif:
        return 'Inactif';
      case RelationStatus.archive:
        return 'Archivé';
    }
  }

  String _getSourceLabel(ContactSource source) {
    switch (source) {
      case ContactSource.referenceClient:
        return 'Référence client';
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

  String _getContactMethodLabel(PreferredContactMethod method) {
    switch (method) {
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

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$day/$month/${date.year}';
  }

  void updateContacts(List<Contact> contacts) {
    _contacts = contacts;
    _buildDataGridRows();
    notifyListeners();
  }

  void appendContacts(List<Contact> newContacts) {
    _contacts = [..._contacts, ...newContacts];
    _dataGridRows.addAll(
      newContacts.map<DataGridRow>(
        (contact) => DataGridRow(
          cells: [
            DataGridCell<bool>(
              columnName: 'selected',
              value: selectedContactIds.contains(contact.id),
            ),
            DataGridCell<String>(columnName: 'fullName', value: contact.fullName),
            DataGridCell<String>(
              columnName: 'roles',
              value: contact.roles.map((r) => _getRoleLabel(r)).join(', '),
            ),
            DataGridCell<String>(
              columnName: 'relationStatus',
              value: _getRelationStatusLabel(contact.relationStatus),
            ),
            DataGridCell<String>(
              columnName: 'phone',
              value: contact.phoneNumbers.isNotEmpty ? contact.phoneNumbers.first : '',
            ),
            DataGridCell<String>(columnName: 'email', value: contact.email),
            DataGridCell<String>(columnName: 'agency', value: contact.agencyId),
            DataGridCell<double>(columnName: 'heatScore', value: contact.heatScore ?? 0.0),
            DataGridCell<double>(columnName: 'matchScore', value: contact.matchScore ?? 0.0),
            DataGridCell<String>(
              columnName: 'lastInteractionDate',
              value: contact.lastInteractionDate != null
                  ? _formatDate(contact.lastInteractionDate!)
                  : '-',
            ),
            DataGridCell<String>(
              columnName: 'source',
              value: contact.source != null ? _getSourceLabel(contact.source!) : '-',
            ),
            DataGridCell<String>(
              columnName: 'preferredContactMethod',
              value: contact.preferredContactMethod != null
                  ? _getContactMethodLabel(contact.preferredContactMethod!)
                  : '-',
            ),
            DataGridCell<String>(columnName: 'tagsCount', value: contact.tags.length.toString()),
            DataGridCell<String>(columnName: 'trustScore', value: contact.trustScore?.toString() ?? '-'),
            DataGridCell<String>(columnName: 'createdAt', value: _formatDate(contact.createdAt)),
            DataGridCell<String>(columnName: 'updatedAt', value: _formatDate(contact.updatedAt)),
            DataGridCell<int>(columnName: 'properties', value: contact.linkedPropertyIds.length),
            DataGridCell<int>(columnName: 'deals', value: contact.linkedDealIds.length),
            DataGridCell<Contact>(columnName: 'actions', value: contact),
          ],
        ),
      ),
    );
    notifyListeners();
  }

  void updateAgencyVisuals({
    required Map<String, String> agencyNamesById,
    required Map<String, String> agencyBrandColorsById,
  }) {
    this.agencyNamesById = agencyNamesById;
    this.agencyBrandColorsById = agencyBrandColorsById;
    notifyListeners();
  }

  Color _resolveAgencyColor(String agencyId) {
    final brandColor = agencyBrandColorsById[agencyId];
    if (brandColor == null || brandColor.trim().isEmpty) {
      return colorScheme.primary;
    }

    try {
      final hex = brandColor.replaceAll('#', '');
      if (hex.length == 6) {
        return Color(int.parse('FF$hex', radix: 16));
      }
      if (hex.length == 8) {
        return Color(int.parse(hex, radix: 16));
      }
    } catch (_) {
      // Fallback below.
    }

    return colorScheme.primary;
  }
}
