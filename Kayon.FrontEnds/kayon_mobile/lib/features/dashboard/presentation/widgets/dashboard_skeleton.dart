import 'package:flutter/material.dart';

class DashboardSkeleton extends StatefulWidget {
  const DashboardSkeleton({super.key});

  @override
  State<DashboardSkeleton> createState() => _DashboardSkeletonState();
}

class _DashboardSkeletonState extends State<DashboardSkeleton>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildHeroSkeleton(),
                  const SizedBox(height: 24),
                  _buildSearchSkeleton(),
                  const SizedBox(height: 32),
                ]),
              ),
            ),
            _buildStatsSkeleton(),
            SliverPadding(
              padding: const EdgeInsets.all(24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 16),
                  _buildChartSkeleton(),
                  const SizedBox(height: 24),
                  _buildActionsSkeleton(),
                ]),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildHeroSkeleton() {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [
            Colors.grey[300]!.withValues(alpha: 0.5 + _controller.value * 0.3),
            Colors.grey[200]!.withValues(alpha: 0.5 + _controller.value * 0.3),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchSkeleton() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.grey[300]!.withValues(
          alpha: 0.5 + _controller.value * 0.3,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }

  Widget _buildStatsSkeleton() {
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: 1.5,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) => Container(
            decoration: BoxDecoration(
              color: Colors.grey[300]!.withValues(
                alpha: 0.5 + _controller.value * 0.3,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          childCount: 4,
        ),
      ),
    );
  }

  Widget _buildChartSkeleton() {
    return Container(
      height: 300,
      decoration: BoxDecoration(
        color: Colors.grey[300]!.withValues(
          alpha: 0.5 + _controller.value * 0.3,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
    );
  }

  Widget _buildActionsSkeleton() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2,
      children: List.generate(
        4,
        (index) => Container(
          decoration: BoxDecoration(
            color: Colors.grey[300]!.withValues(
              alpha: 0.5 + _controller.value * 0.3,
            ),
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }
}
