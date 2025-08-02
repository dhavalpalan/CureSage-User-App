import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/device/device_utility.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class SearchContainer extends StatelessWidget {
  const SearchContainer({
    super.key, required this.searchController, this.onSearch,
  });

  final TextEditingController searchController;
  final VoidCallback? onSearch;

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.0),
      child: TextField(
        controller: searchController,
        decoration: InputDecoration(
          hintText: 'Search medical records by illness',
          border: OutlineInputBorder(),
          prefixIcon: Icon(Iconsax.search_normal),
        ),
        onSubmitted: (value) {
          if (value.isNotEmpty && onSearch != null) {
            onSearch!();
          }
        },
      ),
    );
  }
}