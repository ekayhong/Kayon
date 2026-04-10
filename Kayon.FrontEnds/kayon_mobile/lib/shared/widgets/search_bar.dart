import 'package:flutter/material.dart';

class ListingSearchBar extends StatelessWidget {
  const ListingSearchBar({
    super.key,
    this.onSearch,
    this.onFilterTap,
  });

  final void Function(String)? onSearch;
  final VoidCallback? onFilterTap;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onSearch,
      decoration: InputDecoration(
        hintText: 'Search listings, clients, or transactions',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: IconButton(
          onPressed: onFilterTap,
          icon: const Icon(Icons.tune),
        ),
      ),
    );
  }
}
