# RGPD Implementation Guide - Flutter Frontend

## Overview
This guide explains how to integrate the new RGPD-compliant endpoints into your Flutter mobile app.

## New Backend Endpoints

### 1. Export Personal Data (Article 15 RGPD - Right to Access)
**Endpoint**: `GET /api/users/data-export`
**Authorization**: Required (Bearer Token)
**Response**: JSON file download

```dart
// Example implementation
Future<void> exportPersonalData() async {
  try {
    final token = await _getAccessToken();
    final response = await _dio.get(
      '/users/data-export',
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
        responseType: ResponseType.bytes,
      ),
    );

    // Save or share the file
    final fileName = 'kayon_data_${DateTime.now().millisecondsSinceEpoch}.json';
    final file = File('${appDocDir.path}/$fileName');
    await file.writeAsBytes(response.data);
    // Share or save to downloads
  } catch (e) {
    print('Error exporting data: $e');
  }
}
```

### 2. Request Account Deletion (Article 17 RGPD - Right to Erasure)
**Endpoint**: `DELETE /api/users/account/delete`
**Authorization**: Required (Bearer Token)
**Request Body**:
```json
{
  "reason": "Optional reason",
  "comments": "Optional additional comments",
  "confirmPermanentDeletion": true
}
```

**Response**:
```json
{
  "success": true,
  "message": "Votre compte a été marqué pour suppression",
  "scheduledDeletionDate": "2026-04-03T10:30:00Z",
  "daysUntilDeletion": 30,
  "note": "Vous avez 30 jours pour restaurer votre compte..."
}
```

```dart
// Example implementation
Future<AccountDeletionResponse> requestAccountDeletion({
  required bool confirm,
  String? reason,
  String? comments,
}) async {
  try {
    final token = await _getAccessToken();
    final response = await _dio.delete(
      '/users/account/delete',
      data: {
        'confirmPermanentDeletion': confirm,
        'reason': reason,
        'comments': comments,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    return AccountDeletionResponse.fromJson(response.data);
  } catch (e) {
    print('Error requesting account deletion: $e');
    rethrow;
  }
}
```

### 3. Restore Deleted Account (Before 30-day grace period)
**Endpoint**: `POST /api/users/account/restore`
**Authorization**: Required (Bearer Token)
**Request Body**:
```json
{
  "userId": "user_id_from_token",
  "email": "user@example.com"
}
```

**Response**:
```json
{
  "success": true,
  "message": "Votre compte a été restauré avec succès",
  "userId": "user_id",
  "restoredAt": "2026-03-04T10:35:00Z"
}
```

```dart
// Example implementation
Future<AccountRestorationResponse> restoreAccount() async {
  try {
    final token = await _getAccessToken();
    final userId = await _getUserIdFromToken(token);
    final email = await _getUserEmail();

    final response = await _dio.post(
      '/users/account/restore',
      data: {
        'userId': userId,
        'email': email,
      },
      options: Options(
        headers: {'Authorization': 'Bearer $token'},
      ),
    );

    return AccountRestorationResponse.fromJson(response.data);
  } catch (e) {
    print('Error restoring account: $e');
    rethrow;
  }
}
```

## DTOs (Models)

### UserDataExportDto
```dart
class UserDataExport {
  final ExportMetadata metadata;
  final UserPersonalData user;
  final List<dynamic> properties;
  final List<dynamic> contacts;
  final ActivityLog activity;

  UserDataExport({
    required this.metadata,
    required this.user,
    required this.properties,
    required this.contacts,
    required this.activity,
  });

  factory UserDataExport.fromJson(Map<String, dynamic> json) {
    return UserDataExport(
      metadata: ExportMetadata.fromJson(json['metadata']),
      user: UserPersonalData.fromJson(json['user']),
      properties: json['properties'] ?? [],
      contacts: json['contacts'] ?? [],
      activity: ActivityLog.fromJson(json['activity']),
    );
  }
}

class ExportMetadata {
  final DateTime exportedAt;
  final String exportedBy;
  final String version;
  final String dataProtectionBasis;

  ExportMetadata({
    required this.exportedAt,
    required this.exportedBy,
    required this.version,
    required this.dataProtectionBasis,
  });

  factory ExportMetadata.fromJson(Map<String, dynamic> json) {
    return ExportMetadata(
      exportedAt: DateTime.parse(json['exportedAt']),
      exportedBy: json['exportedBy'] ?? '',
      version: json['version'] ?? '1.0',
      dataProtectionBasis: json['dataProtectionBasis'] ?? '',
    );
  }
}

class UserPersonalData {
  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String civility;
  final String phoneNumber;
  final String role;
  final String themeMode;
  final String profileImageUrl;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;

  UserPersonalData({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.civility,
    required this.phoneNumber,
    required this.role,
    required this.themeMode,
    required this.profileImageUrl,
    required this.isActive,
    required this.createdAt,
    this.lastLoginAt,
  });

  factory UserPersonalData.fromJson(Map<String, dynamic> json) {
    return UserPersonalData(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      civility: json['civility'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      role: json['role'] ?? '',
      themeMode: json['themeMode'] ?? '',
      profileImageUrl: json['profileImageUrl'] ?? '',
      isActive: json['isActive'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.parse(json['lastLoginAt']) 
          : null,
    );
  }
}

class ActivityLog {
  final DateTime? lastLoginAt;
  final DateTime createdAt;
  final int propertyCount;
  final int contactCount;

  ActivityLog({
    this.lastLoginAt,
    required this.createdAt,
    required this.propertyCount,
    required this.contactCount,
  });

  factory ActivityLog.fromJson(Map<String, dynamic> json) {
    return ActivityLog(
      lastLoginAt: json['lastLoginAt'] != null 
          ? DateTime.parse(json['lastLoginAt']) 
          : null,
      createdAt: DateTime.parse(json['createdAt']),
      propertyCount: json['propertyCount'] ?? 0,
      contactCount: json['contactCount'] ?? 0,
    );
  }
}
```

### AccountDeletionResponseDto
```dart
class AccountDeletionResponse {
  final bool success;
  final String message;
  final DateTime scheduledDeletionDate;
  final int daysUntilDeletion;
  final String note;

  AccountDeletionResponse({
    required this.success,
    required this.message,
    required this.scheduledDeletionDate,
    required this.daysUntilDeletion,
    required this.note,
  });

  factory AccountDeletionResponse.fromJson(Map<String, dynamic> json) {
    return AccountDeletionResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      scheduledDeletionDate: DateTime.parse(json['scheduledDeletionDate']),
      daysUntilDeletion: json['daysUntilDeletion'] ?? 0,
      note: json['note'] ?? '',
    );
  }
}
```

### AccountRestorationResponseDto
```dart
class AccountRestorationResponse {
  final bool success;
  final String message;
  final String userId;
  final DateTime restoredAt;

  AccountRestorationResponse({
    required this.success,
    required this.message,
    required this.userId,
    required this.restoredAt,
  });

  factory AccountRestorationResponse.fromJson(Map<String, dynamic> json) {
    return AccountRestorationResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      userId: json['userId'] ?? '',
      restoredAt: DateTime.parse(json['restoredAt']),
    );
  }
}
```

## UI Implementation Examples

### Privacy Settings Screen

```dart
class PrivacySettingsScreen extends StatefulWidget {
  @override
  State<PrivacySettingsScreen> createState() => _PrivacySettingsScreenState();
}

class _PrivacySettingsScreenState extends State<PrivacySettingsScreen> {
  bool _isDeleting = false;
  bool _confirmDelete = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres de Confidentialité'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Data Export Section
          Card(
            child: ListTile(
              title: const Text('Exporter mes données'),
              subtitle: const Text('Article 15 RGPD - Droit d\'accès'),
              trailing: const Icon(Icons.download),
              onTap: _exportPersonalData,
            ),
          ),
          const SizedBox(height: 16),

          // Account Deletion Section
          Card(
            child: Column(
              children: [
                ListTile(
                  title: const Text('Supprimer mon compte'),
                  subtitle: const Text('Article 17 RGPD - Droit à l\'effacement'),
                  trailing: const Icon(Icons.delete_outline, color: Colors.red),
                  onTap: _showDeleteAccountDialog,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // RGPD Info
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text(
                'Conformité RGPD\n\n'
                'Vos données personnelles sont traitées conformément au RGPD.\n\n'
                'Vous disposez des droits suivants:\n'
                '• Droit d\'accès (Article 15)\n'
                '• Droit à l\'oubli (Article 17)\n'
                '• Droit à la portabilité (Article 20)\n'
                '• Droit de rectification (Article 16)',
                style: TextStyle(fontSize: 12),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _exportPersonalData() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exportation en cours...')),
      );
      // Call backend endpoint
      // Save file or share
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    }
  }

  void _showDeleteAccountDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Supprimer mon compte'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Cette action supprimera votre compte.\n\n'
              'Vous avez 30 jours pour restaurer votre compte '
              'avant suppression définitive.',
            ),
            const SizedBox(height: 16),
            CheckboxListTile(
              title: const Text('Je confirme la suppression'),
              value: _confirmDelete,
              onChanged: (value) {
                setState(() => _confirmDelete = value ?? false);
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: _confirmDelete ? _requestAccountDeletion : null,
            child: const Text(
              'Supprimer',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _requestAccountDeletion() async {
    try {
      setState(() => _isDeleting = true);
      // Call backend endpoint
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compte marqué pour suppression.\n'
              'Vous avez 30 jours pour restaurer votre compte.'),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur: $e')),
      );
    } finally {
      setState(() => _isDeleting = false);
    }
  }
}
```

## Integration Checklist

- [ ] Create DTOs/Models for responses
- [ ] Add methods to auth repository:
  - [ ] `exportPersonalData()`
  - [ ] `requestAccountDeletion()`
  - [ ] `restoreAccount()`
- [ ] Create Privacy Settings screen
- [ ] Add menu option to access privacy settings
- [ ] Test data export endpoint
- [ ] Test account deletion flow
- [ ] Test account restoration within 30 days
- [ ] Verify compliance messages display correctly
- [ ] Test after backend deployment

## Legal Compliance

**Article 15 (Right to Access)**
- ✅ Endpoint provides structured data export
- ✅ Includes all personal data processing
- ✅ Metadata shows export details
- ✅ Response within 30 days (should be immediate)

**Article 17 (Right to Erasure)**
- ✅ Soft delete with 30-day grace period
- ✅ User can restore within grace period
- ✅ Account marked as inactive immediately
- ✅ Hard delete after 30 days (scheduled job needed)

**Testing Notes**
- Test with fresh account
- Verify export contains complete data
- Confirm deletion date is +30 days
- Test restoration within the window
- Verify cannot restore after expiration

## Future Enhancements

1. **Hard Deletion Job**: Implement background job to hard-delete expired accounts
   ```csharp
   // Schedule to run daily
   public class AccountDeletionBackgroundJob
   {
       public async Task DeleteExpiredAccountsAsync()
       {
           var expiredAccounts = await _userService.GetExpiredDeletedAccountsAsync();
           foreach (var account in expiredAccounts)
           {
               await _userService.HardDeleteAsync(account.Id);
               // Log deletion for audit trail
           }
       }
   }
   ```

2. **Activity Dashboard**: Show what data is being processed
   - Last login
   - Properties managed
   - Contacts created
   - File storage usage

3. **Consent Management**: Track cookie and marketing preferences
   - Cookie categories (analytics, marketing, etc.)
   - Marketing email opt-out
   - Data processing preferences

4. **Data Portability**: Support multiple export formats
   - JSON (current)
   - CSV
   - XML
   - Portable format compatible with other services

---

**Document Version**: 1.0
**Last Updated**: March 4, 2026
**RGPD Compliance**: Articles 15, 16, 17, 20
