import 'package:flutter/material.dart';

class ViewToggleButtons extends StatelessWidget {
  final bool gridView;
  final ValueChanged<bool> onChanged;
  const ViewToggleButtons({
    super.key,
    required this.gridView,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ToggleButtons(
      isSelected: [gridView, !gridView],
      onPressed: (index) => onChanged(index == 0),
      children: const [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.grid_view),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 12),
          child: Icon(Icons.view_list),
        ),
      ],
    );
  }
}
