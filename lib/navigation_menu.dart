import 'package:curesage/features/main/screens/reviews/ratings_reviews.dart';
import 'package:curesage/features/personalization/screens/settings/settings.dart';
import 'package:curesage/utils/constants/colors.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import 'features/main/screens/home/home.dart';

class NavigationMenu extends StatelessWidget {
  const NavigationMenu({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(NavigationController());
    final darkMode = CHelperfunctions.isDarkMode(context);

    return Scaffold(
      bottomNavigationBar:
      Obx(
              ()=> NavigationBar(
              height: 80,
              elevation: 0,
              selectedIndex: controller.selectedIndex.value,
              onDestinationSelected: (index)=> controller.selectedIndex.value= index,
              backgroundColor: darkMode ? CColors.black: CColors.white,
              indicatorColor: darkMode ? CColors.white.withValues(alpha:0.1): CColors.black.withValues(alpha:0.1),

              destinations: [
                NavigationDestination(icon: Icon(Iconsax.home, color: CColors.primary),label: "Home"),
                const NavigationDestination(icon: Icon(Iconsax.star4, color: CColors.primary),label: "Reviews"),
                const NavigationDestination(icon: Icon(Iconsax.user, color: CColors.primary),label: "Profile"),
              ]
          )
      ),


      body: Obx(()=> controller.screens[controller.selectedIndex.value]),
    );
  }
}

class NavigationController extends GetxController {
  final Rx<int> selectedIndex = 0.obs;

  final List<Widget> screens = [
    const HomeScreen(),
    const ReviewScreen(),
    const SettingScreen(),
  ];
}