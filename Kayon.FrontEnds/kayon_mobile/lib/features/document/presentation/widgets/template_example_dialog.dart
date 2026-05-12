import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/theme/app_theme.dart';

class TemplateExampleDialog extends StatelessWidget {
  const TemplateExampleDialog({super.key});

  static void show(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const TemplateExampleDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800, maxHeight: 600),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.deepBlue,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.code, color: Colors.white, size: 28),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Exemple de template HTML',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Mandat de vente avec variables',
                          style: TextStyle(fontSize: 13, color: Colors.white70),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),

            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer.withValues(alpha: 0.45),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: scheme.primary.withValues(alpha: 0.35),
                        ),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.info_outline, color: scheme.primary),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              'Cet exemple montre comment utiliser les variables dans un template HTML. '
                              'Copiez ce code et modifiez-le selon vos besoins.',
                              style: TextStyle(
                                fontSize: 13,
                                color: scheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Code preview
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: scheme.inverseSurface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'example_template.html',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.white70,
                                  fontFamily: 'monospace',
                                ),
                              ),
                              TextButton.icon(
                                onPressed: () => _copyCode(context),
                                icon: Icon(
                                  Icons.copy,
                                  size: 16,
                                  color: scheme.onInverseSurface.withValues(
                                    alpha: 0.8,
                                  ),
                                ),
                                label: Text(
                                  'Copier',
                                  style: TextStyle(
                                    color: scheme.onInverseSurface.withValues(
                                      alpha: 0.8,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(
                            color: scheme.onInverseSurface.withValues(
                              alpha: 0.22,
                            ),
                          ),
                          const SizedBox(height: 8),
                          SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: SelectableText(
                              _exampleCode,
                              style: TextStyle(
                                fontSize: 12,
                                color: scheme.onInverseSurface,
                                fontFamily: 'monospace',
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Variables utilisées
                    Text(
                      'Variables utilisées dans cet exemple:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: scheme.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _usedVariables.map((variable) {
                        return Chip(
                          label: Text(
                            variable,
                            style: const TextStyle(
                              fontSize: 11,
                              fontFamily: 'monospace',
                            ),
                          ),
                          backgroundColor: AppColors.deepBlue.withValues(
                            alpha: 0.1,
                          ),
                          side: BorderSide(
                            color: AppColors.deepBlue.withValues(alpha: 0.3),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),

            // Footer
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border(top: BorderSide(color: scheme.outlineVariant)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Fermer'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _copyCode(BuildContext context) {
    Clipboard.setData(const ClipboardData(text: _exampleCode));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Code copié dans le presse-papier'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  static const List<String> _usedVariables = [
    '{{agency.logo}}',
    '{{date.today}}',
    '{{property.title}}',
    '{{property.type}}',
    '{{property.address.street}}',
    '{{property.address.zipCode}}',
    '{{property.address.city}}',
    '{{property.livingArea}}',
    '{{property.rooms}}',
    '{{property.price}}',
    '{{owner.fullName}}',
    '{{owner.email}}',
    '{{owner.phone}}',
    '{{agent.fullName}}',
    '{{agent.email}}',
    '{{agent.phone}}',
    '{{agency.name}}',
    '{{agency.address}}',
    '{{agency.phone}}',
    '{{agency.email}}',
    '{{agency.siret}}',
  ];

  static const String _exampleCode = '''<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <title>Mandat de vente - {{property.title}}</title>
    <style>
        body {
            font-family: Arial, sans-serif;
            line-height: 1.6;
            color: #333;
            max-width: 800px;
            margin: 0 auto;
            padding: 20px;
        }
        .header {
            text-align: center;
            border-bottom: 3px solid #3B82F6;
            padding-bottom: 20px;
            margin-bottom: 30px;
        }
        h1 {
            color: #3B82F6;
            font-size: 24px;
        }
        .section-title {
            background-color: #3B82F6;
            color: white;
            padding: 8px 15px;
            font-weight: bold;
            margin-bottom: 15px;
        }
        .info-row {
            display: flex;
            margin-bottom: 10px;
        }
        .info-label {
            font-weight: bold;
            width: 200px;
        }
    </style>
</head>
<body>
    <div class="header">
        <img src="{{agency.logo}}" alt="Logo">
        <h1>MANDAT DE VENTE EXCLUSIF</h1>
        <p>Date: {{date.today}}</p>
    </div>

    <div class="section">
        <div class="section-title">INFORMATIONS SUR LE BIEN</div>
        <div class="info-row">
            <div class="info-label">Titre:</div>
            <div class="info-value">{{property.title}}</div>
        </div>
        <div class="info-row">
            <div class="info-label">Type:</div>
            <div class="info-value">{{property.type}}</div>
        </div>
        <div class="info-row">
            <div class="info-label">Prix:</div>
            <div class="info-value">{{property.price}} €</div>
        </div>
    </div>

    <div class="section">
        <div class="section-title">PROPRIÉTAIRE</div>
        <div class="info-row">
            <div class="info-label">Nom:</div>
            <div class="info-value">{{owner.fullName}}</div>
        </div>
    </div>

    <div class="footer">
        <p><strong>{{agency.name}}</strong></p>
        <p>{{agency.address}} | {{agency.phone}}</p>
    </div>
</body>
</html>''';
}
