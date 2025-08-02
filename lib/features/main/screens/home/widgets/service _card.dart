import 'package:flutter/material.dart';

import '../../../../../utils/helpers/helper_functions.dart';

class ServiceCard extends StatelessWidget {
  const ServiceCard({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,

  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 100,
        height: 125,
        padding: const EdgeInsets.all(10.0),
        decoration: BoxDecoration(
          color: darkMode ? Colors.black : Colors.white,
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              color: darkMode ? Colors.grey.withValues(alpha: 0.3) : Colors.black
                  .withValues(alpha: 0.3),
              blurRadius: 10,
              offset: Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 30,
              color: Color(0xff3677fe),
            ),
            const SizedBox(height: 12.0),
            Text(
              label,
              textAlign: TextAlign.center,
              style: Theme
                  .of(context)
                  .textTheme
                  .labelSmall?.copyWith(fontSize: 12,),
            ),
          ],
        ),
      ),
    );
  }
}