import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:typed_data';
import '../../domain/entities/document_template.dart';
import '../../domain/entities/template_upload_file.dart';
import '../providers/document_providers.dart';
import '../widgets/template_variables_help_panel.dart';
import '../widgets/template_example_dialog.dart';
import '../../../agency/presentation/providers/agency_context_provider.dart';
import '../../../property/domain/entities/property.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../shared/widgets/agency_warning_widget.dart';

class TemplateCreateScreen extends ConsumerStatefulWidget {
  const TemplateCreateScreen({super.key});

  @override
  ConsumerState<TemplateCreateScreen> createState() =>
      _TemplateCreateScreenState();
}

class _TemplateCreateScreenState extends ConsumerState<TemplateCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();

  DocumentTemplateCategory _selectedCategory = DocumentTemplateCategory.mandats;
  String _selectedType = 'poster';
  PropertyType? _selectedPropertyType;
  TransactionType? _selectedTransactionType;

  PlatformFile? _selectedFile;
  Uint8List? _fileBytes;
  bool _isUploading = false;
  bool _showHelp = true;

  final List<String> _templateTypes = [
    'poster',
    'contract',
    'mandate',
    'invoice',
    'report',
    'letter',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = MediaQuery.of(context).size.width > 900;
    final scheme = Theme.of(context).colorScheme;
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final hasAgencySelected =
        currentAgencyId != null && currentAgencyId.isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Nouveau template'),
        actions: [
          if (isDesktop)
            IconButton(
              icon: Icon(_showHelp ? Icons.help : Icons.help_outline),
              onPressed: () => setState(() => _showHelp = !_showHelp),
              tooltip: _showHelp ? 'Masquer l\'aide' : 'Afficher l\'aide',
            ),
        ],
      ),
      body: Row(
        children: [
          Expanded(
            flex: _showHelp && isDesktop ? 2 : 1,
            child: Column(
              children: [
                if (!hasAgencySelected)
                  const AgencyWarningWidget(
                    message:
                        'Aucune agence sélectionnée. Veuillez sélectionner une agence avant de créer un document.',
                  ),
                Expanded(child: _buildForm(context)),
              ],
            ),
          ),
          if (_showHelp && isDesktop)
            Container(
              width: 400,
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                border: Border(left: BorderSide(color: scheme.outlineVariant)),
              ),
              child: const TemplateVariablesHelpPanel(),
            ),
        ],
      ),
      bottomNavigationBar: _buildBottomBar(context),
      floatingActionButton: (!kIsWeb && !isDesktop && _showHelp)
          ? FloatingActionButton(
              onPressed: () => _showHelpBottomSheet(context),
              child: const Icon(Icons.help_outline),
            )
          : null,
    );
  }

  Widget _buildForm(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.deepBlue.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.description,
                    size: 32,
                    color: AppColors.deepBlue,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Créer un template',
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Uploadez un fichier HTML avec des variables',
                        style: TextStyle(
                          fontSize: 14,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Informations de base
            _buildSectionTitle('Informations de base'),
            const SizedBox(height: 16),

            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Nom du template *',
                hintText: 'Ex: Mandat de vente exclusif',
                prefixIcon: Icon(Icons.title),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Le nom est requis';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optionnel)',
                hintText: 'Décrivez l\'usage de ce template',
                prefixIcon: Icon(Icons.notes),
              ),
              maxLines: 3,
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<DocumentTemplateCategory>(
                    initialValue: _selectedCategory,
                    decoration: const InputDecoration(
                      labelText: 'Catégorie *',
                      prefixIcon: Icon(Icons.category),
                    ),
                    items: DocumentTemplateCategory.values.map((category) {
                      return DropdownMenuItem(
                        value: category,
                        child: Text(category.label),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedCategory = value);
                      }
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedType,
                    decoration: const InputDecoration(
                      labelText: 'Type *',
                      prefixIcon: Icon(Icons.style),
                    ),
                    items: _templateTypes.map((type) {
                      return DropdownMenuItem(
                        value: type,
                        child: Text(_getTypeLabel(type)),
                      );
                    }).toList(),
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedType = value);
                      }
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<PropertyType?>(
                    initialValue: _selectedPropertyType,
                    decoration: const InputDecoration(
                      labelText: 'Type de bien (optionnel)',
                      prefixIcon: Icon(Icons.home_work_outlined),
                    ),
                    items: [
                      const DropdownMenuItem<PropertyType?>(
                        value: null,
                        child: Text('Tous les biens'),
                      ),
                      ...PropertyType.values.map((value) {
                        return DropdownMenuItem<PropertyType?>(
                          value: value,
                          child: Text(_propertyTypeLabel(value)),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedPropertyType = value);
                    },
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: DropdownButtonFormField<TransactionType?>(
                    initialValue: _selectedTransactionType,
                    decoration: const InputDecoration(
                      labelText: 'Type de transaction (optionnel)',
                      prefixIcon: Icon(Icons.swap_horiz),
                    ),
                    items: [
                      const DropdownMenuItem<TransactionType?>(
                        value: null,
                        child: Text('Toutes les transactions'),
                      ),
                      ...TransactionType.values.map((value) {
                        return DropdownMenuItem<TransactionType?>(
                          value: value,
                          child: Text(_transactionTypeLabel(value)),
                        );
                      }),
                    ],
                    onChanged: (value) {
                      setState(() => _selectedTransactionType = value);
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Upload de fichier
            _buildSectionTitle('Fichier HTML'),
            const SizedBox(height: 16),

            _buildFileUploadZone(),

            if (_selectedFile != null) ...[
              const SizedBox(height: 16),
              _buildFilePreview(),
            ],

            const SizedBox(height: 32),

            // Info box
            _buildInfoBox(),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    final scheme = Theme.of(context).colorScheme;

    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        color: scheme.onSurface,
      ),
    );
  }

  Widget _buildFileUploadZone() {
    final scheme = Theme.of(context).colorScheme;

    return InkWell(
      onTap: _pickFile,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(32),
        decoration: BoxDecoration(
          color: scheme.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: _selectedFile != null
                ? AppColors.deepBlue
                : scheme.outlineVariant,
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              _selectedFile != null ? Icons.check_circle : Icons.cloud_upload,
              size: 48,
              color: _selectedFile != null
                  ? AppColors.deepBlue
                  : scheme.onSurfaceVariant,
            ),
            const SizedBox(height: 16),
            Text(
              _selectedFile != null
                  ? 'Fichier sélectionné'
                  : 'Cliquez pour sélectionner un fichier HTML',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: _selectedFile != null
                    ? AppColors.deepBlue
                    : scheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Formats acceptés: .html, .htm (max 500 KB)',
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilePreview() {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.deepBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.html, color: AppColors.deepBlue, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedFile!.name,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: scheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  _formatFileSize(_selectedFile!.size),
                  style: TextStyle(
                    fontSize: 12,
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              setState(() {
                _selectedFile = null;
                _fileBytes = null;
              });
            },
            tooltip: 'Supprimer',
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBox() {
    final scheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.primaryContainer.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scheme.primary.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.info_outline, color: scheme.primary, size: 24),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comment créer un template ?',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: scheme.onPrimaryContainer,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '1. Créez un fichier HTML avec votre mise en page\n'
                      '2. Utilisez des variables au format {{objet.propriété}}\n'
                      '3. Consultez l\'aide pour voir les variables disponibles\n'
                      '4. Uploadez votre fichier HTML',
                      style: TextStyle(
                        fontSize: 13,
                        color: scheme.onPrimaryContainer,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => TemplateExampleDialog.show(context),
            icon: const Icon(Icons.code, size: 18),
            label: const Text('Voir un exemple de template'),
            style: OutlinedButton.styleFrom(
              foregroundColor: scheme.primary,
              side: BorderSide(color: scheme.primary.withValues(alpha: 0.5)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final currentAgencyId = ref.watch(currentAgencyProvider);
    final hasAgencySelected =
        currentAgencyId != null && currentAgencyId.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          OutlinedButton(
            onPressed: _isUploading ? null : () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed:
                _isUploading || _selectedFile == null || !hasAgencySelected
                ? null
                : _handleSubmit,
            icon: _isUploading
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.upload),
            label: Text(
              _isUploading ? 'Upload en cours...' : 'Créer le template',
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _pickFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['html', 'htm'],
        withData: true,
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Vérifier la taille (500 KB max)
        if (file.size > 500 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Le fichier est trop volumineux (max 500 KB)'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          return;
        }

        setState(() {
          _selectedFile = file;
          _fileBytes = file.bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la sélection du fichier: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    }
  }

  Future<void> _handleSubmit() async {
    final currentAgencyId = ref.read(currentAgencyProvider);
    if (currentAgencyId == null || currentAgencyId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Veuillez sélectionner une agence avant de créer un document.',
          ),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedFile == null || _fileBytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Veuillez sélectionner un fichier HTML'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() => _isUploading = true);

    try {
      final uploadUseCase = ref.read(uploadDocumentTemplateUseCaseProvider);

      final templateFile = TemplateUploadFile(
        name: _selectedFile!.name,
        bytes: _fileBytes,
      );

      await uploadUseCase(
        name: _nameController.text.trim(),
        category: _selectedCategory,
        file: templateFile,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        type: _selectedType,
        propertyType: _selectedPropertyType,
        transactionType: _selectedTransactionType,
      );

      // Invalider le cache pour rafraîchir la liste
      ref.invalidate(documentTemplatesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Template créé avec succès'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  void _showHelpBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.9,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        builder: (context, scrollController) => Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: Theme.of(context).colorScheme.outlineVariant,
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    const Text(
                      'Variables disponibles',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.close),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              const Expanded(child: TemplateVariablesHelpPanel()),
            ],
          ),
        ),
      ),
    );
  }

  String _getTypeLabel(String type) {
    switch (type) {
      case 'poster':
        return 'Affiche';
      case 'contract':
        return 'Contrat';
      case 'mandate':
        return 'Mandat';
      case 'invoice':
        return 'Facture';
      case 'report':
        return 'Rapport';
      case 'letter':
        return 'Lettre';
      default:
        return type;
    }
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String _propertyTypeLabel(PropertyType value) {
    switch (value) {
      case PropertyType.apartment:
        return 'Appartement';
      case PropertyType.house:
        return 'Maison';
      case PropertyType.land:
        return 'Terrain';
      case PropertyType.commercial:
        return 'Commerce';
      case PropertyType.parking:
        return 'Parking';
      case PropertyType.building:
        return 'Immeuble';
      case PropertyType.office:
        return 'Bureau';
      case PropertyType.other:
        return 'Autre';
    }
  }

  String _transactionTypeLabel(TransactionType value) {
    switch (value) {
      case TransactionType.sale:
        return 'Vente';
      case TransactionType.rental:
        return 'Location';
      case TransactionType.lifeAnnuity:
        return 'Viager';
      case TransactionType.bareOwnership:
        return 'Nue-propriete';
      case TransactionType.usufructSale:
        return 'Vente d\'usufruit';
    }
  }
}
