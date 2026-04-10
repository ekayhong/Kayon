import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../features/login/presentation/providers/auth_notifier.dart';
import '../providers/billing_provider.dart';

class DonationScreen extends ConsumerStatefulWidget {
  const DonationScreen({super.key});

  @override
  ConsumerState<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends ConsumerState<DonationScreen> {
  @override
  Widget build(BuildContext context) {
    final billingState = ref.watch(billingNotifierProvider);

    return Stack(
      children: [
        CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeader(context),
                  const SizedBox(height: 32),
                  _buildWebsitePricingSection(context),
                  const SizedBox(height: 24),
                  _buildQuickDonations(context, ref),
                ]),
              ),
            ),
          ],
        ),
        if (billingState.isLoading)
          Container(
            color: Colors.black26,
            child: const Center(child: CircularProgressIndicator()),
          ),
      ],
    );
  }

  Widget _buildHeader(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: isDark
                      ? [
                          colorScheme.primary.withValues(alpha: 0.25),
                          colorScheme.secondary.withValues(alpha: 0.25),
                        ]
                      : [colorScheme.primary, colorScheme.secondary],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.favorite,
                color: colorScheme.onPrimary,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Kayon est gratuit. Votre soutien compte.',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Kayon est développé avec passion depuis Cagnes-sur-Mer. Si la plateforme vous aide, un petit don fait vraiment la différence.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontSize: 16,
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickDonations(BuildContext context, WidgetRef ref) {
    final amounts = [5, 10, 25, 50];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Soutenir Kayon',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Choisissez un montant libre pour contribuer au projet.',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: amounts.map((amount) {
            return _DonationAmountCard(
              amount: amount,
              onTap: () => _handleQuickDonation(context, ref, amount),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildWebsitePricingSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Tarifs Kayon',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Simple. Transparent. Accessible.',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        const _WebsitePlanCard(
          title: 'Découverte',
          price: 'Gratuit',
          priceSuffix: '+ don libre',
          description:
              'Parfait pour démarrer et tester la plateforme sans engagement.',
          features: [
            '50 biens',
            '100 contacts',
            '3 photos / bien',
            '30 documents',
          ],
          badgeLabel: 'Actuel',
          highlighted: true,
          ctaLabel: 'Plan actuel',
        ),
        const SizedBox(height: 12),
        _WebsitePlanCard(
          title: 'Starter',
          price: '~9€',
          priceSuffix: '/ mois',
          description:
              'Pour les agents indépendants qui veulent aller plus loin.',
          features: [
            '100 biens',
            '300 contacts',
            '6 photos / bien',
            '60 documents',
          ],
          badgeLabel: 'En réflexion',
          ctaLabel: 'Bientôt disponible',
          onCtaTap: () => _showPlanComingSoon(context, 'Starter'),
        ),
        const SizedBox(height: 12),
        _WebsitePlanCard(
          title: 'Pro',
          price: '~29€',
          priceSuffix: '/ mois',
          description: 'Pour les agences en croissance avec une équipe active.',
          features: [
            '300 biens',
            '1 000 contacts',
            '15 photos / bien',
            'Documents illimités',
          ],
          badgeLabel: 'En réflexion',
          ctaLabel: 'Bientôt disponible',
          onCtaTap: () => _showPlanComingSoon(context, 'Pro'),
        ),
        const SizedBox(height: 12),
        _WebsitePlanCard(
          title: 'Agence+',
          price: '~59€',
          priceSuffix: '/ mois',
          description: 'Pour les agences établies sans aucune limite.',
          features: [
            'Biens illimités',
            'Contacts illimités',
            '30 photos / bien',
            'Documents illimités',
          ],
          badgeLabel: 'En réflexion',
          ctaLabel: 'Bientôt disponible',
          onCtaTap: () => _showPlanComingSoon(context, 'Agence+'),
        ),
      ],
    );
  }

  void _showPlanComingSoon(BuildContext context, String planName) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Le plan $planName sera bientôt disponible. Nous vous préviendrons dès son ouverture.',
        ),
      ),
    );
  }

  void _handleQuickDonation(
    BuildContext context,
    WidgetRef ref,
    int amount,
  ) async {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final user = authNotifier.currentUser;
    final userEmail = user?.email;
    final userId = user?.id;

    final notifier = ref.read(billingNotifierProvider.notifier);

    // Créer un checkout pour un don ponctuel
    final checkoutUrl = await notifier.createDonationCheckout(
      amountMinor: amount * 100, // Convertir en centimes
      currency: 'eur',
      recurring: false,
      userId: userId,
      customerEmail: userEmail,
    );

    if (context.mounted) {
      if (checkoutUrl != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Redirection vers le paiement de $amount€...'),
          ),
        );
        // Ouvrir le checkoutUrl dans le navigateur
        if (await canLaunchUrl(Uri.parse(checkoutUrl))) {
          await launchUrl(
            Uri.parse(checkoutUrl),
            mode: LaunchMode.externalApplication,
          );
        } else {
          if (context.mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Impossible d\'ouvrir le lien de paiement'),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } else {
        final state = ref.read(billingNotifierProvider);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              state.error ?? 'Impossible de lancer le paiement pour le moment.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _DonationAmountCard extends StatelessWidget {
  const _DonationAmountCard({required this.amount, required this.onTap});

  final int amount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(
            color: isDark
                ? colorScheme.outline
                : colorScheme.surfaceContainerHighest,
          ),
          borderRadius: BorderRadius.circular(12),
          color: isDark ? colorScheme.surface : colorScheme.surface,
        ),
        child: Text(
          '$amount€',
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.w600,
            fontSize: 18,
          ),
        ),
      ),
    );
  }
}

class _WebsitePlanCard extends StatelessWidget {
  const _WebsitePlanCard({
    required this.title,
    required this.price,
    required this.priceSuffix,
    required this.description,
    required this.features,
    this.ctaLabel,
    this.onCtaTap,
    this.badgeLabel,
    this.highlighted = false,
  });

  final String title;
  final String price;
  final String priceSuffix;
  final String description;
  final List<String> features;
  final String? ctaLabel;
  final VoidCallback? onCtaTap;
  final String? badgeLabel;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: highlighted
            ? colorScheme.primary.withValues(alpha: isDark ? 0.10 : 0.05)
            : (isDark ? colorScheme.surface : colorScheme.surface),
        border: Border.all(
          color: highlighted
              ? colorScheme.primary
              : (isDark
                    ? colorScheme.outline
                    : colorScheme.surfaceContainerHighest),
          width: highlighted ? 2 : 1,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (badgeLabel != null) ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: highlighted
                      ? colorScheme.primary.withValues(alpha: 0.18)
                      : colorScheme.secondary.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeLabel!,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: highlighted
                        ? colorScheme.primary
                        : colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
          ],
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 14,
                        color: colorScheme.onSurface.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                price,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                  fontSize: 28,
                ),
              ),
              if (priceSuffix.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(left: 4),
                  child: Text(
                    priceSuffix,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontSize: 14,
                      color: colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          ...features.map(
            (feature) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    size: 18,
                    color: colorScheme.primary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      feature,
                      style: Theme.of(
                        context,
                      ).textTheme.bodyMedium?.copyWith(fontSize: 14),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (ctaLabel != null) ...[
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onCtaTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: highlighted
                      ? colorScheme.primary
                      : colorScheme.surfaceContainerHighest,
                  foregroundColor: highlighted
                      ? colorScheme.onPrimary
                      : colorScheme.onSurface,
                ),
                child: Text(ctaLabel!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
