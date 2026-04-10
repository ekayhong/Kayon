import 'package:flutter/material.dart';

class MobileHorizontalChoiceItem<T> {
  const MobileHorizontalChoiceItem({
    required this.value,
    required this.label,
    this.icon,
  });

  final T value;
  final String label;
  final IconData? icon;
}

class MobileHorizontalChoiceField<T> extends StatefulWidget {
  const MobileHorizontalChoiceField({
    super.key,
    this.label,
    required this.options,
    required this.value,
    required this.onChanged,
    this.helperText,
    this.height = 44,
  });

  final String? label;
  final String? helperText;
  final List<MobileHorizontalChoiceItem<T>> options;
  final T? value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  State<MobileHorizontalChoiceField<T>> createState() =>
      _MobileHorizontalChoiceFieldState<T>();
}

class _MobileHorizontalChoiceFieldState<T>
    extends State<MobileHorizontalChoiceField<T>> {
  final ScrollController _scrollController = ScrollController();
  bool _showLeftIndicator = false;
  bool _showRightIndicator = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_updateIndicators);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void didUpdateWidget(covariant MobileHorizontalChoiceField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    WidgetsBinding.instance.addPostFrameCallback((_) => _updateIndicators());
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_updateIndicators)
      ..dispose();
    super.dispose();
  }

  void _updateIndicators() {
    if (!_scrollController.hasClients) {
      return;
    }

    final position = _scrollController.position;
    final nextShowLeft = position.pixels > 4;
    final nextShowRight = position.pixels < position.maxScrollExtent - 4;

    if (nextShowLeft != _showLeftIndicator ||
        nextShowRight != _showRightIndicator) {
      setState(() {
        _showLeftIndicator = nextShowLeft;
        _showRightIndicator = nextShowRight;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.label != null && widget.label!.trim().isNotEmpty) ...[
          Text(widget.label!, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
        ],
        SizedBox(
          height: widget.height,
          child: Stack(
            children: [
              ListView.separated(
                controller: _scrollController,
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.only(right: 44),
                itemCount: widget.options.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final option = widget.options[index];
                  final isSelected = widget.value == option.value;

                  return InkWell(
                    onTap: () => widget.onChanged(option.value),
                    borderRadius: BorderRadius.circular(20),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? colorScheme.primaryContainer
                            : colorScheme.surfaceContainerHighest,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: isSelected
                              ? colorScheme.primary
                              : Colors.transparent,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (option.icon != null) ...[
                            Icon(
                              option.icon,
                              size: 16,
                              color: isSelected
                                  ? colorScheme.onPrimaryContainer
                                  : colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 6),
                          ],
                          Text(
                            option.label,
                            style: Theme.of(context).textTheme.labelLarge
                                ?.copyWith(
                                  color: isSelected
                                      ? colorScheme.onPrimaryContainer
                                      : colorScheme.onSurfaceVariant,
                                  fontWeight: isSelected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
              if (_showLeftIndicator)
                _ScrollIndicatorOverlay(
                  alignment: Alignment.centerLeft,
                  icon: Icons.chevron_left_rounded,
                  colorScheme: colorScheme,
                ),
              if (_showRightIndicator)
                _ScrollIndicatorOverlay(
                  alignment: Alignment.centerRight,
                  icon: Icons.chevron_right_rounded,
                  colorScheme: colorScheme,
                ),
            ],
          ),
        ),
        if (widget.helperText != null && widget.helperText!.trim().isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              widget.helperText!,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _ScrollIndicatorOverlay extends StatelessWidget {
  const _ScrollIndicatorOverlay({
    required this.alignment,
    required this.icon,
    required this.colorScheme,
  });

  final Alignment alignment;
  final IconData icon;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final isLeft = alignment == Alignment.centerLeft;

    return IgnorePointer(
      child: Align(
        alignment: alignment,
        child: Container(
          width: 48,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: isLeft ? Alignment.centerRight : Alignment.centerLeft,
              end: isLeft ? Alignment.centerLeft : Alignment.centerRight,
              colors: [
                colorScheme.surface.withValues(alpha: 0),
                colorScheme.surface,
              ],
            ),
          ),
          child: Align(
            alignment: alignment,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: colorScheme.surface.withValues(alpha: 0.96),
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.outlineVariant),
              ),
              child: Icon(icon, size: 18, color: colorScheme.primary),
            ),
          ),
        ),
      ),
    );
  }
}
