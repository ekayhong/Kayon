import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/debug/performance_overlay.dart' as debug;
import '../../../l10n/app_localizations.dart';
import '../domain/entities/dashboard_stats.dart';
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
  late final int _currentHour;

  @override
  void initState() {
    super.initState();
    _currentHour = DateTime.now().hour;
  }

  Future<void> _reloadDashboard() async {
    final _ = await ref.refresh(dashboardStatsProvider.future);
  }

  @override
  Widget build(BuildContext context) {
    final dashboardAsync = ref.watch(dashboardStatsProvider);
    final l10n = AppLocalizations.of(context)!;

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
              Text('${l10n.dashboardErrorPrefix}: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () => unawaited(_reloadDashboard()),
                child: Text(l10n.commonRetry),
              ),
            ],
          ),
        ),
        data: (stats) => RefreshIndicator(
          onRefresh: _reloadDashboard,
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
    final l10n = AppLocalizations.of(context)!;
    final greeting = _currentHour < 12
        ? l10n.dashboardGreetingMorning
        : _currentHour < 18
        ? l10n.dashboardGreetingAfternoon
        : l10n.dashboardGreetingEvening;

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
                  l10n.navDashboard,
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.dashboardHeroSubtitle,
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

  Widget _buildAnimatedStatsGrid(BuildContext context, DashboardStats stats) {
    final l10n = AppLocalizations.of(context)!;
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
            delegate: SliverChildBuilderDelegate(
            (context, index) {
              return [
                AnimatedStatCard(
                  title: l10n.dashboardStatProperties,
                  value: stats.totalProperties,
                  icon: Icons.apartment_rounded,
                  color: const Color(0xFF667eea),
                  subtitle:
                      '${stats.activeProperties} ${l10n.dashboardStatActiveSuffix}',
                ),
                AnimatedStatCard(
                  title: l10n.dashboardStatContacts,
                  value: stats.totalContacts,
                  icon: Icons.people_rounded,
                  color: const Color(0xFFf093fb),
                ),
                AnimatedStatCard(
                  title: l10n.dashboardStatAgencies,
                  value: stats.totalAgencies,
                  icon: Icons.business_rounded,
                  color: const Color(0xFF4facfe),
                ),
                AnimatedStatCard(
                  title: l10n.dashboardStatOccupancy,
                  value: stats.occupancyRate.toInt(),
                  icon: Icons.trending_up_rounded,
                  color: const Color(0xFF43e97b),
                  subtitle: '${stats.occupancyRate.toStringAsFixed(1)}%',
                ),
              ][index];
            },
            childCount: 4,
          ),
          );
        },
      ),
    );
  }

  Widget _buildChartsSection(BuildContext context, DashboardStats stats) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dashboardStatusBreakdown,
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
                        label: l10n.dashboardStatusAvailable,
                        value: stats.availableProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF43e97b).withValues(alpha: 0.85)
                            : const Color(0xFF43e97b),
                      ),
                    if (stats.underOfferProperties > 0)
                      ChartData(
                        label: l10n.dashboardStatusUnderOffer,
                        value: stats.underOfferProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFFfa709a).withValues(alpha: 0.85)
                            : const Color(0xFFfa709a),
                      ),
                    if (stats.soldProperties > 0)
                      ChartData(
                        label: l10n.dashboardStatusSold,
                        value: stats.soldProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF667eea).withValues(alpha: 0.85)
                            : const Color(0xFF667eea),
                      ),
                    if (stats.rentedProperties > 0)
                      ChartData(
                        label: l10n.dashboardStatusRented,
                        value: stats.rentedProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFF4facfe).withValues(alpha: 0.85)
                            : const Color(0xFF4facfe),
                      ),
                    if (stats.archivedProperties > 0)
                      ChartData(
                        label: l10n.dashboardStatusArchived,
                        value: stats.archivedProperties.toDouble(),
                        color: isDark
                            ? const Color(0xFFa8a8a8).withValues(alpha: 0.85)
                            : const Color(0xFFa8a8a8),
                      ),
                    if (stats.withdrawnProperties > 0)
                      ChartData(
                        label: l10n.dashboardStatusWithdrawn,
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
                        l10n.dashboardStatusAvailable,
                        stats.availableProperties,
                        const Color(0xFF43e97b),
                      ),
                    if (stats.underOfferProperties > 0)
                      _buildLegendItem(
                        l10n.dashboardStatusUnderOffer,
                        stats.underOfferProperties,
                        const Color(0xFFfa709a),
                      ),
                    if (stats.soldProperties > 0)
                      _buildLegendItem(
                        l10n.dashboardStatusSold,
                        stats.soldProperties,
                        const Color(0xFF667eea),
                      ),
                    if (stats.rentedProperties > 0)
                      _buildLegendItem(
                        l10n.dashboardStatusRented,
                        stats.rentedProperties,
                        const Color(0xFF4facfe),
                      ),
                    if (stats.archivedProperties > 0)
                      _buildLegendItem(
                        l10n.dashboardStatusArchived,
                        stats.archivedProperties,
                        const Color(0xFFa8a8a8),
                      ),
                    if (stats.withdrawnProperties > 0)
                      _buildLegendItem(
                        l10n.dashboardStatusWithdrawn,
                        stats.withdrawnProperties,
                        const Color(0xFFf093fb),
                      ),
                  ],
                ),
              ] else
                Text(
                  l10n.dashboardNoStatusData,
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
    final l10n = AppLocalizations.of(context)!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.dashboardQuickActionsTitle,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 16),
        Column(
          children: [
            _buildActionCardLarge(
              context,
              l10n.dashboardActionNewPropertyTitle,
              l10n.dashboardActionNewPropertySubtitle,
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
              l10n.dashboardActionNewContactTitle,
              l10n.dashboardActionNewContactSubtitle,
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
              l10n.dashboardActionNewTransactionTitle,
              l10n.dashboardActionNewTransactionSubtitle,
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
              l10n.dashboardActionSupportKayonTitle,
              l10n.dashboardActionSupportKayonSubtitle,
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
