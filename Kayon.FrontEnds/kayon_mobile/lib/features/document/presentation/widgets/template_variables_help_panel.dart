import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';

class TemplateVariablesHelpPanel extends StatefulWidget {
  const TemplateVariablesHelpPanel({super.key});

  @override
  State<TemplateVariablesHelpPanel> createState() =>
      _TemplateVariablesHelpPanelState();
}

class _TemplateVariablesHelpPanelState
    extends State<TemplateVariablesHelpPanel> {
  String _searchQuery = '';
  String? _selectedCategory;

  final Map<String, List<VariableInfo>> _variables = {
    'Bien immobilier': [
      VariableInfo('{{property.id}}', 'ID du bien', '65f3ab12...'),
      VariableInfo(
        '{{property.propertyCode}}',
        'Reference du bien',
        'AB-2503-001',
      ),
      VariableInfo('{{property.reference}}', 'Alias reference', 'AB-2503-001'),
      VariableInfo('{{property.internalCode}}', 'Code interne', 'INT-458'),
      VariableInfo('{{property.keyNumber}}', 'Numero de cle', 'C-12'),
      VariableInfo(
        '{{property.title}}',
        'Titre du bien',
        'Appartement T3 avec balcon',
      ),
      VariableInfo(
        '{{property.description}}',
        'Description complète',
        'Bel appartement...',
      ),
      VariableInfo(
        '{{property.type}}',
        'Type de bien',
        'Appartement, Maison, Terrain',
      ),
      VariableInfo(
        '{{property.transactionType}}',
        'Type de transaction',
        'Vente, Location',
      ),
      VariableInfo('{{property.status}}', 'Statut', 'available, sold...'),
      VariableInfo('{{property.price}}', 'Prix', '250 000 €'),
      VariableInfo('{{property.netSellerPrice}}', 'Prix net vendeur', '250000'),
      VariableInfo(
        '{{property.agencyFeesIncludedPrice}}',
        'Prix FAI',
        '262500',
      ),
      VariableInfo('{{property.monthlyRent}}', 'Loyer mensuel', '1200'),
      VariableInfo('{{property.monthlyCharges}}', 'Charges mensuelles', '120'),
      VariableInfo('{{property.propertyTax}}', 'Taxe fonciere', '950'),
      VariableInfo('{{property.housingTax}}', 'Taxe habitation', '0'),
      VariableInfo(
        '{{property.agencyCommission}}',
        'Commission agence',
        '12500',
      ),
      VariableInfo('{{property.livingArea}}', 'Surface habitable', '75 m²'),
      VariableInfo('{{property.landArea}}', 'Surface terrain', '500 m²'),
      VariableInfo('{{property.totalArea}}', 'Surface totale', '92'),
      VariableInfo('{{property.livingRoomArea}}', 'Surface sejour', '28'),
      VariableInfo('{{property.terraceArea}}', 'Surface terrasse', '12'),
      VariableInfo('{{property.gardenArea}}', 'Surface jardin', '45'),
      VariableInfo('{{property.rooms}}', 'Nombre de pièces', '4'),
      VariableInfo('{{property.bedrooms}}', 'Nombre de chambres', '3'),
      VariableInfo('{{property.bathrooms}}', 'Nombre de salles de bain', '1'),
      VariableInfo('{{property.roomsCount}}', 'Nombre de pieces (brut)', '4'),
      VariableInfo(
        '{{property.bedroomsCount}}',
        'Nombre de chambres (brut)',
        '3',
      ),
      VariableInfo('{{property.bathroomsCount}}', 'Nombre de sdb (brut)', '1'),
      VariableInfo(
        '{{property.showerRoomsCount}}',
        'Nombre de salles d\'eau',
        '1',
      ),
      VariableInfo('{{property.toiletsCount}}', 'Nombre de WC', '2'),
      VariableInfo('{{property.floor}}', 'Étage', '2ème étage'),
      VariableInfo('{{property.buildingFloorsCount}}', 'Etages immeuble', '5'),
      VariableInfo('{{property.orientation}}', 'Orientation', 'Sud-Est'),
      VariableInfo(
        '{{property.constructionYear}}',
        'Année de construction',
        '2010',
      ),
      VariableInfo('{{property.energyDiagnosis}}', 'DPE', 'C'),
      VariableInfo('{{property.energyLabel}}', 'DPE (etiquette)', 'C'),
      VariableInfo('{{property.climateLabel}}', 'GES (etiquette)', 'A'),
      VariableInfo('{{property.energyCostMinMax}}', 'Cout energie', '950'),
      VariableInfo(
        '{{property.energyReferenceYear}}',
        'Annee ref energie',
        '2021',
      ),
      VariableInfo('{{property.heatingType}}', 'Type de chauffage', 'electric'),
      VariableInfo('{{property.kitchenType}}', 'Type de cuisine', 'equipped'),
      VariableInfo('{{property.view}}', 'Vue', 'Mer'),
      VariableInfo('{{property.exposure}}', 'Exposition', 'Sud'),
      VariableInfo('{{property.generalCondition}}', 'Etat general', 'Tres bon'),
      VariableInfo(
        '{{property.availableDate}}',
        'Date disponibilite',
        '2026-03-10',
      ),
      VariableInfo('{{property.listedDate}}', 'Date publication', '2026-03-10'),
      VariableInfo('{{property.soldDate}}', 'Date vente', '2026-03-10'),
      VariableInfo('{{property.mandateType}}', 'Type mandat', 'simple'),
      VariableInfo('{{property.mandateNumber}}', 'Numero mandat', 'M-2026-001'),
      VariableInfo(
        '{{property.owner}}',
        'Nom proprietaire libre',
        'Jean Dupont',
      ),
      VariableInfo(
        '{{property.buyerContact}}',
        'Contact acheteur libre',
        'Marie Martin',
      ),
      VariableInfo(
        '{{property.ownerContactId}}',
        'ID contact proprietaire',
        '65f3...',
      ),
      VariableInfo(
        '{{property.notaryContactId}}',
        'ID contact notaire',
        '65f3...',
      ),
      VariableInfo(
        '{{property.syndicContactId}}',
        'ID contact syndic',
        '65f3...',
      ),
      VariableInfo(
        '{{property.salesOrigin}}',
        'Origine vente',
        'Recommandation',
      ),
      VariableInfo('{{property.saleReason}}', 'Motif vente', 'Mutation'),
      VariableInfo(
        '{{property.isSignboardDisplayed}}',
        'Panneau affiche',
        'true/false',
      ),
      VariableInfo(
        '{{property.isWindowDisplayEnabled}}',
        'Vitrine activee',
        'true/false',
      ),
      VariableInfo('{{property.agencyId}}', 'ID agence', '65f3...'),
      VariableInfo(
        '{{property.negotiatorUserId}}',
        'ID negociateur',
        '65f3...',
      ),
      VariableInfo('{{property.address.street}}', 'Rue', '12 rue de la Paix'),
      VariableInfo('{{property.address.city}}', 'Ville', 'Paris'),
      VariableInfo('{{property.address.postalCode}}', 'Code postal', '75001'),
      VariableInfo('{{property.address.zipCode}}', 'Code postal', '75001'),
      VariableInfo(
        '{{property.address.district}}',
        'Arrondissement / Quartier',
        '16ème',
      ),
      VariableInfo('{{property.address.country}}', 'Pays', 'France'),
    ],
    'Photos': [
      VariableInfo('{{property.medias.size}}', 'Nombre de photos', '5'),
      VariableInfo(
        '{{property.medias[0].url}}',
        'URL de la première photo',
        'https://storage.com/photo1.jpg',
      ),
      VariableInfo(
        '{{property.medias[0].description}}',
        'Description de la première photo',
        'Salon lumineux avec vue mer',
      ),
      VariableInfo(
        '{{ for photo in property.medias }}',
        'Boucle sur toutes les photos',
        'Parcourt chaque photo',
      ),
      VariableInfo(
        '{{photo.url}}',
        'URL de la photo (dans une boucle)',
        'https://storage.com/photo.jpg',
      ),
      VariableInfo(
        '{{photo.description}}',
        'Description de la photo (dans une boucle)',
        'Cuisine équipée moderne',
      ),
      VariableInfo(
        '{{photo.id}}',
        'ID de la photo (dans une boucle)',
        'media-123',
      ),
      VariableInfo(
        '{{photo.type}}',
        'Type de média (dans une boucle)',
        'photo',
      ),
      VariableInfo(
        '{{for.index}}',
        'Index de la photo (dans une boucle)',
        '0, 1, 2...',
      ),
    ],
    'Propriétaire': [
      VariableInfo('{{owner.firstName}}', 'Prénom', 'Jean'),
      VariableInfo('{{owner.lastName}}', 'Nom', 'Dupont'),
      VariableInfo('{{owner.fullName}}', 'Nom complet', 'Jean Dupont'),
      VariableInfo('{{owner.email}}', 'Email', 'jean.dupont@email.com'),
      VariableInfo('{{owner.phone}}', 'Téléphone', '06 12 34 56 78'),
      VariableInfo('{{owner.address}}', 'Adresse complète', '12 rue...'),
    ],
    'Contact / Acheteur': [
      VariableInfo('{{contact.firstName}}', 'Prénom', 'Marie'),
      VariableInfo('{{contact.lastName}}', 'Nom', 'Martin'),
      VariableInfo('{{contact.fullName}}', 'Nom complet', 'Marie Martin'),
      VariableInfo('{{contact.email}}', 'Email', 'marie.martin@email.com'),
      VariableInfo('{{contact.phone}}', 'Téléphone', '06 98 76 54 32'),
      VariableInfo('{{contact.role}}', 'Rôle', 'Acheteur, Locataire'),
    ],
    'Agent': [
      VariableInfo('{{agent.id}}', 'ID utilisateur', '65f3...'),
      VariableInfo('{{agent.firstName}}', 'Prénom', 'Sophie'),
      VariableInfo('{{agent.lastName}}', 'Nom', 'Bernard'),
      VariableInfo('{{agent.fullName}}', 'Nom complet', 'Sophie Bernard'),
      VariableInfo('{{agent.email}}', 'Email', 'sophie.bernard@agence.com'),
      VariableInfo('{{agent.phone}}', 'Téléphone', '01 23 45 67 89'),
      VariableInfo('{{agent.title}}', 'Titre', 'Agent immobilier'),
      VariableInfo('{{agent.role}}', 'Role', 'commercial'),
      VariableInfo('{{agent.civility}}', 'Civilite', 'mr, mrs...'),
    ],
    'Agence': [
      VariableInfo('{{agency.id}}', 'ID agence', '65f3...'),
      VariableInfo('{{agency.code}}', 'Code agence', 'K7XQ'),
      VariableInfo('{{agency.name}}', 'Nom de l\'agence', 'Kayon Immobilier'),
      VariableInfo('{{agency.logo}}', 'Logo (URL)', 'https://...'),
      VariableInfo('{{agency.logoUrl}}', 'Logo URL (alias)', 'https://...'),
      VariableInfo('{{agency.email}}', 'Email', 'contact@kayon.com'),
      VariableInfo('{{agency.phone}}', 'Téléphone', '01 23 45 67 89'),
      VariableInfo('{{agency.address}}', 'Adresse', '10 avenue...'),
      VariableInfo('{{agency.website}}', 'Site web', 'www.kayon.com'),
      VariableInfo('{{agency.siret}}', 'SIRET', '123 456 789 00012'),
      VariableInfo('{{agency.businessId}}', 'SIREN/Business ID', '123456789'),
      VariableInfo(
        '{{agency.establishmentId}}',
        'Etablissement ID',
        '12345678900012',
      ),
      VariableInfo('{{agency.legalForm}}', 'Forme juridique', 'SARL'),
      VariableInfo('{{agency.nafApeCode}}', 'Code NAF/APE', '6831Z'),
      VariableInfo('{{agency.managerName}}', 'Nom gerant', 'Alice Martin'),
      VariableInfo(
        '{{agency.vatIntraCommunity}}',
        'TVA intracom',
        'FR00123456789',
      ),
      VariableInfo(
        '{{agency.geographicArea}}',
        'Zone geographique',
        'Ile-de-France',
      ),
      VariableInfo('{{agency.brandColor}}', 'Couleur marque', '#1E40AF'),
    ],
    'Transaction': [
      VariableInfo(
        '{{transaction.id}}',
        'Numéro de transaction',
        'TRX-2024-001',
      ),
      VariableInfo('{{transaction.date}}', 'Date', '15/01/2024'),
      VariableInfo('{{transaction.amount}}', 'Montant', '250 000 €'),
      VariableInfo('{{transaction.commission}}', 'Commission', '12 500 €'),
      VariableInfo('{{transaction.status}}', 'Statut', 'En cours, Finalisée'),
    ],
    'Dates': [
      VariableInfo('{{date.today}}', 'Date du jour', '15/01/2024'),
      VariableInfo('{{date.now}}', 'Date et heure', '15/01/2024 14:30'),
      VariableInfo('{{date.year}}', 'Année', '2024'),
      VariableInfo('{{date.month}}', 'Mois (numero)', '1-12'),
      VariableInfo('{{date.day}}', 'Jour', '15'),
    ],
  };

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final filteredCategories = _getFilteredCategories();

    return Column(
      children: [
        // Search bar
        Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              TextField(
                decoration: InputDecoration(
                  hintText: 'Rechercher une variable...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchQuery.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 20),
                          onPressed: () {
                            setState(() => _searchQuery = '');
                          },
                        )
                      : null,
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value.toLowerCase());
                },
              ),
              const SizedBox(height: 12),
              // Copy all button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _copyAllVariables(context),
                  icon: const Icon(Icons.copy_all, size: 18),
                  label: const Text('Copier toutes les variables'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.deepBlue,
                    side: const BorderSide(color: AppColors.deepBlue),
                  ),
                ),
              ),
            ],
          ),
        ),

        // Category filter chips
        if (_searchQuery.isEmpty)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('Toutes'),
                  selected: _selectedCategory == null,
                  onSelected: (_) {
                    setState(() => _selectedCategory = null);
                  },
                ),
                const SizedBox(width: 8),
                ..._variables.keys.map((category) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(category),
                      selected: _selectedCategory == category,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

        const SizedBox(height: 16),

        // Variables list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: filteredCategories.length,
            itemBuilder: (context, index) {
              final category = filteredCategories.keys.elementAt(index);
              final variables = filteredCategories[category]!;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12, top: 8),
                    child: Row(
                      children: [
                        Icon(
                          _getCategoryIcon(category),
                          size: 20,
                          color: AppColors.deepBlue,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            category,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: scheme.onSurface,
                            ),
                          ),
                        ),
                        // Copy category button
                        IconButton(
                          icon: const Icon(Icons.copy_all, size: 18),
                          onPressed: () => _copyCategoryVariables(
                            context,
                            category,
                            variables,
                          ),
                          tooltip:
                              'Copier toutes les variables de cette catégorie',
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  ...variables.map((variable) => _buildVariableCard(variable)),
                  const SizedBox(height: 16),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildVariableCard(VariableInfo variable) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      child: InkWell(
        onTap: () => _copyToClipboard(variable.syntax),
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.deepBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        variable.syntax,
                        style: const TextStyle(
                          fontSize: 13,
                          fontFamily: 'monospace',
                          color: AppColors.deepBlue,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(Icons.copy, size: 16, color: scheme.onSurfaceVariant),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                variable.description,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Exemple: ${variable.example}',
                style: TextStyle(
                  fontSize: 12,
                  color: scheme.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Map<String, List<VariableInfo>> _getFilteredCategories() {
    if (_searchQuery.isEmpty && _selectedCategory == null) {
      return _variables;
    }

    final filtered = <String, List<VariableInfo>>{};

    _variables.forEach((category, variables) {
      // Filter by selected category
      if (_selectedCategory != null && category != _selectedCategory) {
        return;
      }

      // Filter by search query
      final filteredVars = variables.where((variable) {
        if (_searchQuery.isEmpty) return true;
        return variable.syntax.toLowerCase().contains(_searchQuery) ||
            variable.description.toLowerCase().contains(_searchQuery) ||
            variable.example.toLowerCase().contains(_searchQuery);
      }).toList();

      if (filteredVars.isNotEmpty) {
        filtered[category] = filteredVars;
      }
    });

    return filtered;
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Bien immobilier':
        return Icons.home_work;
      case 'Photos':
        return Icons.photo_library;
      case 'Propriétaire':
        return Icons.person;
      case 'Contact / Acheteur':
        return Icons.people;
      case 'Agent':
        return Icons.badge;
      case 'Agence':
        return Icons.business;
      case 'Transaction':
        return Icons.swap_horiz;
      case 'Dates':
        return Icons.calendar_today;
      default:
        return Icons.code;
    }
  }

  void _copyToClipboard(String text) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$text copié dans le presse-papier'),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _copyAllVariables(BuildContext context) {
    final allVariables = <String>[];
    _variables.forEach((category, variables) {
      allVariables.addAll(variables.map((v) => v.syntax));
    });

    final text = allVariables.join('\n');
    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${allVariables.length} variables copiées dans le presse-papier',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Voir',
          onPressed: () {
            _showCopiedVariablesDialog(context, allVariables);
          },
        ),
      ),
    );
  }

  void _copyCategoryVariables(
    BuildContext context,
    String category,
    List<VariableInfo> variables,
  ) {
    final variablesList = variables.map((v) => v.syntax).toList();
    final text = variablesList.join('\n');

    Clipboard.setData(ClipboardData(text: text));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${variablesList.length} variables de "$category" copiées',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'Voir',
          onPressed: () {
            _showCopiedVariablesDialog(context, variablesList);
          },
        ),
      ),
    );
  }

  void _showCopiedVariablesDialog(
    BuildContext context,
    List<String> variables,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Variables copiées'),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: SelectableText(
              variables.join('\n'),
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Fermer'),
          ),
        ],
      ),
    );
  }
}

class VariableInfo {
  final String syntax;
  final String description;
  final String example;

  VariableInfo(this.syntax, this.description, this.example);
}
