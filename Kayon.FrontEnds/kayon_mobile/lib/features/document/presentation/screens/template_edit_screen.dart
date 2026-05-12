import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../domain/entities/document_template.dart';
import '../../domain/entities/template_upload_file.dart';
import '../providers/document_providers.dart';
import '../../../property/domain/entities/property.dart';
import '../../../../core/theme/app_theme.dart';

class TemplateEditScreen extends ConsumerStatefulWidget {
  final DocumentTemplate template;

  const TemplateEditScreen({super.key, required this.template});

  @override
  ConsumerState<TemplateEditScreen> createState() => _TemplateEditScreenState();
}

class _TemplateEditScreenState extends ConsumerState<TemplateEditScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _descriptionController;

  late DocumentTemplateCategory _selectedCategory;
  late String _selectedType;
  PropertyType? _selectedPropertyType;
  TransactionType? _selectedTransactionType;

  bool _isUpdating = false;
  PlatformFile? _newHtmlFile;
  bool _htmlFileChanged = false;

  final List<String> _templateTypes = [
    'poster',
    'contract',
    'mandate',
    'invoice',
    'report',
    'letter',
  ];

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.template.name);
    _descriptionController = TextEditingController(
      text: widget.template.description,
    );
    _selectedCategory = widget.template.category;
    _selectedType = widget.template.type;
    _selectedPropertyType = widget.template.propertyType;
    _selectedTransactionType = widget.template.transactionType;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Modifier le template')),
      body: SingleChildScrollView(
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
                      Icons.edit_document,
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
                          'Modifier le template',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Modifiez les informations du template',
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
              _buildSectionTitle('Informations'),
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

              // Fichier info (read-only)
              _buildSectionTitle('Fichier'),
              const SizedBox(height: 16),

              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: scheme.surfaceContainerLowest,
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
                      child: const Icon(
                        Icons.html,
                        color: AppColors.deepBlue,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.template.name,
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
                            'Version ${widget.template.version} • ${_formatFileSize(widget.template.fileSize)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: scheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.lock_outline,
                      size: 20,
                      color: scheme.onSurfaceVariant,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Bouton pour changer le fichier HTML
              OutlinedButton.icon(
                onPressed: _pickHtmlFile,
                icon: const Icon(Icons.upload_file),
                label: Text(
                  _newHtmlFile == null
                      ? 'Changer le fichier HTML'
                      : 'Fichier HTML sélectionné',
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),

              if (_newHtmlFile != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: scheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: scheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.check_circle,
                          color: scheme.primary,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Nouveau fichier: ${_newHtmlFile!.name}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: scheme.onSurface,
                                ),
                              ),
                              Text(
                                _formatFileSize(_newHtmlFile!.size),
                                style: TextStyle(
                                  fontSize: 11,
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
                              _newHtmlFile = null;
                              _htmlFileChanged = false;
                            });
                          },
                          tooltip: 'Annuler',
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: _buildBottomBar(context),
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

  Widget _buildBottomBar(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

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
            onPressed: _isUpdating ? null : () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _isUpdating ? null : _handleSubmit,
            icon: _isUpdating
                ? SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.save),
            label: Text(_isUpdating ? 'Enregistrement...' : 'Enregistrer'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isUpdating = true);

    try {
      // 1. Mettre à jour les métadonnées du template
      final updateUseCase = ref.read(updateDocumentTemplateUseCaseProvider);

      await updateUseCase(
        id: widget.template.id,
        name: _nameController.text.trim(),
        category: _selectedCategory,
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        type: _selectedType,
        propertyType: _selectedPropertyType,
        transactionType: _selectedTransactionType,
      );

      // 2. Si un nouveau fichier HTML a été sélectionné, le mettre à jour
      if (_newHtmlFile != null && _htmlFileChanged) {
        final updateHtmlUseCase = ref.read(
          updateTemplateHtmlContentUseCaseProvider,
        );

        final uploadFile = TemplateUploadFile(
          name: _newHtmlFile!.name,
          bytes: _newHtmlFile!.bytes,
          path: _newHtmlFile!.path,
        );

        await updateHtmlUseCase(
          templateId: widget.template.id,
          file: uploadFile,
        );
      }

      // Invalider le cache pour rafraîchir la liste
      ref.invalidate(documentTemplatesProvider);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _newHtmlFile != null && _htmlFileChanged
                  ? 'Template et fichier HTML modifiés avec succès'
                  : 'Template modifié avec succès',
            ),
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
        setState(() => _isUpdating = false);
      }
    }
  }

  Future<void> _pickHtmlFile() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['html', 'htm'],
        withData: true, // Pour avoir les bytes
      );

      if (result != null && result.files.isNotEmpty) {
        final file = result.files.first;

        // Vérifier la taille (max 500 KB)
        if (file.size > 500 * 1024) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Le fichier HTML doit faire moins de 500 KB'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
          return;
        }

        setState(() {
          _newHtmlFile = file;
          _htmlFileChanged = true;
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
