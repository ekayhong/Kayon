import 'package:flutter/material.dart';
import '../../../../shared/widgets/property_card_skeleton.dart';

class PropertyGridSkeletonSliver extends StatelessWidget {
  const PropertyGridSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final crossAxisCount = screenWidth > 1920
        ? 5
        : (screenWidth > 1280 ? 4 : (screenWidth > 768 ? 3 : 2));

    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) => const PropertyCardSkeleton(),
        childCount: 8,
      ),
    );
  }
}

class PropertyListSkeletonSliver extends StatelessWidget {
  const PropertyListSkeletonSliver({super.key});

  @override
  Widget build(BuildContext context) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) => const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: PropertyCardSkeleton(),
        ),
        childCount: 4,
      ),
    );
  }
}
