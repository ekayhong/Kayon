import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/debug/performance_overlay.dart' as debug;
import 'providers/dashboard_providers.dart';
import 'widgets/hero_search_bar.dart';
import 'widgets/donut_chart.dart';
import 'widgets/animated_stat_card.dart';
import 'widgets/dashboard_skeleton.dart';
import '../../donation/presentation/screens/donation_screen.dart';
import '../../transaction/presentation/widgets/transaction_create_drawer.dart';
import '../../contact/presentation/pages/contact_create_page.dart';
import '../../property/presentation/property_create_page.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardStatsProvider);

    return debug.PerformanceOverlay(
      componentName: 'DashboardScreen',
      child: dashboardAsync.when(
        loading: () => const DashboardSkeleton(),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 48, color: Colors.red),
              const SizedBox(height: 16),
              Text('Erreur: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => ref.refresh(dashboardStatsProvider),
                child: const Text('Réessayer'),
              ),
            ],
          ),
        ),
        data: (stats) => RefreshIndicator(
          onRefresh: () async => ref.refresh(dashboardStatsProvider),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeroSection(context),
                    const SizedBox(height: 24),
                    const HeroSearchBar(),
                    const SizedBox(height: 32),
                  ]),
                ),
              ),
              _buildAnimatedStatsGrid(context, stats),
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([
                    const SizedBox(height: 16),
                    _buildChartsSection(context, stats),
                    const SizedBox(height: 24),
                    _buildQuickActions(context),
                  ]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroSection(BuildContext context) {
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Bonjour'
        : hour < 18
        ? 'Bon après-midi'
        : 'Bonsoir';

    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF667eea).withValues(alpha: 0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  greeting,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tableau de bord',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Gérez votre activité en un coup d\'œil',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.8),
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.dashboard_rounded,
              size: 48,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAnimatedStatsGrid(BuildContext context, dynamic stats) {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverLayoutBuilder(
        builder: (context, constraints) {
          final crossAxisCount = constraints.crossAxisExtent > 1200
              ? 4
              : constraints.crossAxisExtent > 800
              ? 2
              : 1;

          return SliverGrid(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: crossAxisCount,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: 1.5,
            ),
            delegate: SliverChildListDelegate([
              AnimatedStatCard(
                title: 'Biens',
                value: stats.totalProperties,
                icon: Icons.apartment_rounded,
                color: const Color(0xFF667eea),
                subtitle: '${stats.activeProperties} actifs',
              ),
              AnimatedStatCard(
                title: 'Contacts',
                value: stats.totalContacts,
                icon: Icons.people_rounded,
                color: const Color(0xFFf093fb),
              ),
              AnimatedStatCard(
                title: 'Agences',
                value: stats.totalAgencies,
                icon: Icons.business_rounded,
                color: const Color(0xFF4facfe),
              ),
              AnimatedStatCard(
                title: 'Occupation',
                value: stats.occupancyRate.toInt(),
                icon: Icons.trending_up_rounded,
                color: const Color(0xFF43e97b),
                subtitle: '${stats.occupancyRate.toStringAsFixed(1)}%',
              ),
            ]),
          );
        },
      ),
    );
  }

  Widget _buildChartsSection(BuildContext context, dynamic stats) {
    // Afficher toujours la section pour le debug
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Répartition par statut',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              if (!isDark)
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
            ],
          ),
          child: Column(
            children: [
              // Debug: Afficher les valeurs
              Text(
                'Debug: Disponible=${stats.availableProperties}, Sous offre=${stats.underOfferProperties}, Vendu=${stats.soldProperties}, Loué=${stats.rentedProperties}, Archivé=${stats.archivedProperties}, Retiré=${stats.withdrawnProperties}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontSize: 10,
                  color: colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
              const SizedBox(height: 12),
              if (stats.availableProperties > 0 ||
                  stats.underOfferProperties > 0 ||
                  stats.soldProperties > 0 ||
                  stats.rentedProperties > 0 ||
                  stats.archivedProperties > 0 ||
                  stats.withdrawnProperties > 0) ...[
                DonutChart(
                  size: 180,
                  data: [
                    if (stats.availableProperties > 0)
                      ChartData(
                        label: 'Disponible',
                        value: stats.availableProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF43e97b).withValues(alpha: 0.85)
                            : const Color(0xFF43e97b),
                      ),
                    if (stats.underOfferProperties > 0)
                      ChartData(
                        label: 'Sous offre',
                        value: stats.underOfferProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFFfa709a).withValues(alpha: 0.85)
                            : const Color(0xFFfa709a),
                      ),
                    if (stats.soldProperties > 0)
                      ChartData(
                        label: 'Vendu',
                        value: stats.soldProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF667eea).withValues(alpha: 0.85)
                            : const Color(0xFF667eea),
                      ),
                    if (stats.rentedProperties > 0)
                      ChartData(
                        label: 'Loué',
                        value: stats.rentedProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF4facfe).withValues(alpha: 0.85)
                            : const Color(0xFF4facfe),
                      ),
                    if (stats.archivedProperties > 0)
                      ChartData(
                        label: 'Archivé',
                        value: stats.archivedProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFFa8a8a8).withValues(alpha: 0.85)
                            : const Color(0xFFa8a8a8),
                      ),
                    if (stats.withdrawnProperties > 0)
                      ChartData(
                        label: 'Retiré',
                        value: stats.withdrawnProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFFf093fb).withValues(alpha: 0.85)
                            : const Color(0xFFf093fb),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    if (stats.availableProperties > 0)
                      _buildLegendItem(
                        'Disponible',
                        stats.availableProperties,
                        const Color(0xFF43e97b),
                      ),
                    if (stats.underOfferProperties > 0)
                      _buildLegendItem(
                        'Sous offre',
                        stats.underOfferProperties,
                        const Color(0xFFfa709a),
                      ),
                    if (stats.soldProperties > 0)
                      _buildLegendItem(
                        'Vendu',
                        stats.soldProperties,
                        const Color(0xFF667eea),
                      ),
                    if (stats.rentedProperties > 0)
                      _buildLegendItem(
                        'Loué',
                        stats.rentedProperties,
                        const Color(0xFF4facfe),
                      ),
                    if (stats.archivedProperties > 0)
                      _buildLegendItem(
                        'Archivé',
                        stats.archivedProperties,
                        const Color(0xFFa8a8a8),
                      ),
                    if (stats.withdrawnProperties > 0)
                      _buildLegendItem(
                        'Retiré',
                        stats.withdrawnProperties,
                        const Color(0xFFf093fb),
                      ),
                  ],
                ),
              ] else
                const Text(
                  'Aucune donnée de statut disponible',
                  style: TextStyle(color: Colors.grey),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLegendItem(String label, int value, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: colorScheme.onSurface,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(width: 4),
        Text(
          '($value)',
          style: TextStyle(
            fontSize: 13,
            color: colorScheme.onSurface.withValues(alpha: isDark ? 0.7 : 0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Actions rapides',
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        // Version liste verticale avec grandes cartes
        Column(
          children: [
            _buildActionCardLarge(
              context,
              'Nouveau bien',
              'Ajouter une propriété à votre catalogue',
              Icons.add_home_rounded,
              const Color(0xFF667eea),
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const PropertyCreatePage(),
                  fullscreenDialog: true,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildActionCardLarge(
              context,
              'Nouveau contact',
              'Créer une fiche client ou prospect',
              Icons.person_add_rounded,
              const Color(0xFFf093fb),
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const ContactCreatePage(),
                  fullscreenDialog: true,
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildActionCardLarge(
              context,
              'Nouvelle transaction',
              'Enregistrer une vente ou location',
              Icons.receipt_long_rounded,
              const Color(0xFF4facfe),
              () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => const TransactionCreateDrawer(),
                ),
              ),
            ),
            const SizedBox(height: 12),
            _buildActionCardLarge(
              context,
              'Soutenir Kayon',
              'Contribuer au développement de l\'application',
              Icons.favorite_rounded,
              const Color(0xFFFF6B9D),
              () => Navigator.of(
                context,
              ).push(MaterialPageRoute(builder: (_) => const DonationScreen())),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildActionCardLarge(
    BuildContext context,
    String title,
    String subtitle,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? scheme.surfaceContainerHigh : scheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isDark
                ? color.withValues(alpha: 0.35)
                : color.withValues(alpha: 0.2),
            width: 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: isDark
                  ? Colors.black.withValues(alpha: 0.22)
                  : color.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: color.withValues(alpha: isDark ? 0.22 : 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: scheme.onSurface,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: scheme.onSurfaceVariant,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios_rounded,
              color: scheme.onSurfaceVariant,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
