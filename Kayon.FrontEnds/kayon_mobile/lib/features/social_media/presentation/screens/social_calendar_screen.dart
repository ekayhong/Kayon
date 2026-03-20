import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/responsive/breakpoints.dart';
import '../../domain/entities/social_entities.dart';
import '../providers/social_media_providers.dart';
import '../widgets/social_ui_kit.dart';

class SocialCalendarScreen extends ConsumerWidget {
  const SocialCalendarScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(socialCalendarProvider);
    final notifier = ref.read(socialCalendarProvider.notifier);

    return Scaffold(
      backgroundColor: SocialPalette.coldBackground,
      appBar: AppBar(
        title: const Text('Calendrier social'),
        backgroundColor: SocialPalette.coldBackground,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const _FilterBar(),
            const SizedBox(height: 12),
            Expanded(
              child: Breakpoints.isDesktop(context)
                  ? Row(
                      children: SocialPlatform.values.map((platform) {
                        final platformItems = items
                            .where((e) => e.platform == platform)
                            .toList();
                        return Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: _CalendarColumn(
                              platform: platform,
                              items: platformItems,
                              onMove: (item) async {
                                await notifier.moveItem(
                                  item.id,
                                  item.startAt.add(const Duration(hours: 1)),
                                  item.platform,
                                );
                              },
                            ),
                          ),
                        );
                      }).toList(),
                    )
                  : ListView(
                      children: SocialPlatform.values.map((platform) {
                        final platformItems = items
                            .where((e) => e.platform == platform)
                            .toList();
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: _CalendarColumn(
                            platform: platform,
                            items: platformItems,
                            onMove: (item) async {
                              await notifier.moveItem(
                                item.id,
                                item.startAt.add(const Duration(hours: 1)),
                                item.platform,
                              );
                            },
                          ),
                        );
                      }).toList(),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar();

  @override
  Widget build(BuildContext context) {
    return FrostedBoard(
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: const [
          _FilterDrop(label: 'Agence'),
          _FilterDrop(label: 'Utilisateur'),
          _FilterDrop(label: 'Type de bien'),
        ],
      ),
    );
  }
}

class _FilterDrop extends StatelessWidget {
  final String label;

  const _FilterDrop({required this.label});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 180,
      child: DropdownButtonFormField<String>(
        decoration: InputDecoration(labelText: label),
        items: const [DropdownMenuItem(value: 'all', child: Text('Tous'))],
        onChanged: (_) {},
      ),
    );
  }
}

class _CalendarColumn extends StatelessWidget {
  final SocialPlatform platform;
  final List<SocialCalendarItem> items;
  final Future<void> Function(SocialCalendarItem item) onMove;

  const _CalendarColumn({
    required this.platform,
    required this.items,
    required this.onMove,
  });

  @override
  Widget build(BuildContext context) {
    return FrostedBoard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SocialHeaderChip(platform: platform),
          const SizedBox(height: 10),
          Expanded(
            child: ListView.separated(
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 8),
              itemBuilder: (_, index) {
                final item = items[index];
                return Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: SocialPalette.border),
                  ),
                  child: ListTile(
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        item.imageUrl,
                        width: 44,
                        height: 44,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 44,
                          height: 44,
                          color: const Color(0xFFEEF0F4),
                          child: const Icon(
                            Icons.image_not_supported_outlined,
                            size: 20,
                            color: Color(0xFF9CA3AF),
                          ),
                        ),
                      ),
                    ),
                    title: Text(
                      item.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    subtitle: Text(
                      '${item.startAt.hour.toString().padLeft(2, '0')}:${item.startAt.minute.toString().padLeft(2, '0')} - ${statusLabel(item.status)}',
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.drag_indicator_rounded),
                      onPressed: () => onMove(item),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
