import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/common/widgets/custom_shapes/container/primary_header_container.dart';
import 'package:curesage/common/widgets/list_tiles/setting_menu_tile.dart';
import 'package:curesage/features/main/screens/home/widgets/section_heading.dart';
import 'package:curesage/features/main/screens/medical_history/history.dart';
import 'package:curesage/features/personalization/screens/profile/profile.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/re_auth_login_form.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/diseases.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/location_controller.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/pdf_exporter.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/reauthentication_form.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/recent_visits.dart';
import 'package:curesage/features/personalization/screens/settings/widgets/verify_otp.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../common/widgets/list_tiles/user_profile_tile.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';

  class SettingScreen extends StatelessWidget {
  const SettingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final geolocationController = Get.put(GeolocationController());
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            PrimaryHeaderContainer(
                child: Column(
                  children: [
                    CAppBar(
                      title: Text(
                        "Account",
                        style: Theme.of(context)
                            .textTheme
                            .headlineMedium!
                            .apply(color: Colors.white),
                      ),
                    ),
                    UserProfileTitle(),
                    const SizedBox(height: 32.0),
                  ],
                )),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  const SectionHeading(
                    title: "Account Settings",
                    showActionButton: false,
                  ),
                  const SizedBox(height: 16),
                  SettingMenuTile(
                      icon: Iconsax.profile_circle,
                      title: "My Account",
                      subtitle: "Make changes to your account",
                      onTap: ()=>Get.to(()=>ProfileScreen())),
                  SettingMenuTile(
                      icon: Iconsax.clock,
                      title: "Recent visits",
                      subtitle: "View the list of your recent visits to clinic",
                      onTap: ()=>Get.to(()=>RecentVisits())),
                  SettingMenuTile(
                      icon: Iconsax.shield_cross,
                      title: "Diseases",
                      subtitle: "View a list of illnesses you had",
                      onTap: ()=>Get.to(()=>Diseases())),

                  const SizedBox(height: 32),
                  const SectionHeading(
                    title: "App Settings",
                    showActionButton: false,
                  ),
                  const SizedBox(height: 16),
                  Obx(() => SettingMenuTile(
                    icon: Iconsax.map_1,
                    title: "Geolocation",
                    subtitle: "Allow application to access your location",
                    trailing: Switch(
                      value: geolocationController.isGeolocationEnabled.value,
                      onChanged: (value) => geolocationController.toggleGeolocation(value, context),
                    ),
                    onTap: () {},
                  )),
                  SettingMenuTile(
                      icon: Iconsax.document_upload,
                      title: "Download Data",
                      subtitle: "Download your prescription on your device",
                      onTap: () => PdfExporter.showDownloadDialog(context)),

                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(onPressed: () => AuthenticationRepository.instance.logout(), child: const Text("Logout")),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}
