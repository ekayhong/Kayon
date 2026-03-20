import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../features/login/presentation/providers/auth_notifier.dart';
import '../providers/billing_provider.dart';
import '../../domain/entities/plan.dart';

class DonationScreen extends ConsumerStatefulWidget {
  const DonationScreen({super.key});

  @override
  ConsumerState<DonationScreen> createState() => _DonationScreenState();
}

class _DonationScreenState extends ConsumerState<DonationScreen> {
  @override
  Widget build(BuildContext context) {
    final plansAsync = ref.watch(plansProvider);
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
                  _buildQuickDonations(context, ref),
                  const SizedBox(height: 24),
                  _buildPlansSection(context, ref, plansAsync),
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
                    'Soutenez Kayon',
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Votre soutien nous aide à améliorer la plateforme',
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
          'Don ponctuel',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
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

  Widget _buildPlansSection(
    BuildContext context,
    WidgetRef ref,
    AsyncValue<List<Plan>> plansAsync,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Soutien mensuel',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 4),
        Text(
          'Devenez un soutien régulier',
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const SizedBox(height: 16),
        plansAsync.when(
          loading: () => const Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: CircularProgressIndicator(),
            ),
          ),
          error: (error, stack) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                children: [
                  const Icon(Icons.error_outline, color: Colors.red, size: 48),
                  const SizedBox(height: 16),
                  Text(
                    'Erreur lors du chargement des plans',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    error.toString(),
                    style: TextStyle(color: Colors.grey[500], fontSize: 12),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => ref.refresh(plansProvider),
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            ),
          ),
          data: (plans) {
            if (plans.isEmpty) {
              // Afficher les plans statiques par défaut si l'API ne retourne rien
              return Column(
                children: [
                  _PlanCard(
                    title: 'Supporter',
                    amount: 5,
                    description: 'Soutenez le développement',
                    features: const [
                      'Accès à toutes les fonctionnalités',
                      'Badge supporter',
                    ],
                    onTap: () => _handleSubscription(context, ref, 5),
                  ),
                  const SizedBox(height: 12),
                  _PlanCard(
                    title: 'Contributeur',
                    amount: 15,
                    description: 'Contribuez activement',
                    features: const [
                      'Tout du plan Supporter',
                      'Priorité support',
                      'Accès anticipé',
                    ],
                    highlighted: true,
                    onTap: () => _handleSubscription(context, ref, 15),
                  ),
                  const SizedBox(height: 12),
                  _PlanCard(
                    title: 'Mécène',
                    amount: 50,
                    description: 'Devenez mécène',
                    features: const [
                      'Tout du plan Contributeur',
                      'Influence sur la roadmap',
                      'Remerciements',
                    ],
                    onTap: () => _handleSubscription(context, ref, 50),
                  ),
                ],
              );
            }

            // Afficher les plans depuis l'API
            return Column(
              children: plans.asMap().entries.map((entry) {
                final index = entry.key;
                final plan = entry.value;
                return Column(
                  children: [
                    if (index > 0) const SizedBox(height: 12),
                    _PlanCard(
                      title: plan.name,
                      amount: (plan.priceMinor / 100).round(),
                      description: plan.description ?? '',
                      features: plan.features,
                      highlighted: index == 1, // Mettre en avant le 2ème plan
                      onTap: () =>
                          _handleSubscriptionWithPlan(context, ref, plan),
                    ),
                  ],
                );
              }).toList(),
            );
          },
        ),
      ],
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
              state.error ?? 'Erreur lors de la création du paiement',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleSubscription(
    BuildContext context,
    WidgetRef ref,
    int amount,
  ) async {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final user = authNotifier.currentUser;
    final userEmail = user?.email;
    final userId = user?.id;

    final notifier = ref.read(billingNotifierProvider.notifier);

    // Créer un checkout pour un abonnement
    final checkoutUrl = await notifier.createDonationCheckout(
      amountMinor: amount * 100, // Convertir en centimes
      currency: 'eur',
      recurring: true,
      userId: userId,
      customerEmail: userEmail,
    );

    if (context.mounted) {
      if (checkoutUrl != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Redirection vers l\'abonnement $amount€/mois...'),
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
              state.error ?? 'Erreur lors de la création de l\'abonnement',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _handleSubscriptionWithPlan(
    BuildContext context,
    WidgetRef ref,
    Plan plan,
  ) async {
    final authNotifier = ref.read(authNotifierProvider.notifier);
    final user = authNotifier.currentUser;
    final userEmail = user?.email;
    final userId = user?.id;

    final notifier = ref.read(billingNotifierProvider.notifier);

    // Créer un checkout pour un abonnement avec un plan spécifique
    final checkoutUrl = await notifier.createDonationCheckout(
      amountMinor: plan.priceMinor,
      currency: 'eur',
      recurring: true,
      userId: userId,
      customerEmail: userEmail,
    );

    if (context.mounted) {
      if (checkoutUrl != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Redirection vers l\'abonnement ${plan.name}...'),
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
              state.error ?? 'Erreur lors de la création de l\'abonnement',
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

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.title,
    required this.amount,
    required this.description,
    required this.features,
    required this.onTap,
    this.highlighted = false,
  });

  final String title;
  final int amount;
  final String description;
  final List<String> features;
  final VoidCallback onTap;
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
                '$amount€',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colorScheme.primary,
                  fontSize: 28,
                ),
              ),
              Text(
                '/mois',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 14,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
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
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: highlighted
                    ? colorScheme.primary
                    : colorScheme.secondary,
                foregroundColor: colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: Text(
                highlighted ? 'Plan recommandé' : 'Choisir',
                style: Theme.of(
                  context,
                ).textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
