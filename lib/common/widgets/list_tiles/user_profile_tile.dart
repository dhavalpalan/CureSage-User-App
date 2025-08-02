import 'package:curesage/features/personalization/controllers/user_controller.dart';
import 'package:curesage/features/personalization/screens/profile/profile.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../utils/constants/image_strings.dart';

class UserProfileTitle extends StatelessWidget {
  const UserProfileTitle({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    return ListTile(
      leading: ClipOval(
        child: Image.asset(
          CImages.user,
          fit: BoxFit.cover,
          width: 60,
          height: 60,
        ),
      ),
      title: Text(
        controller.user.value.fullName,
        style: Theme.of(context)
            .textTheme
            .headlineSmall!
            .apply(color: Colors.white),
      ),
      subtitle: Text(
        controller.user.value.email,
        style: Theme.of(context)
            .textTheme
            .bodyMedium!
            .apply(color: Colors.white),
      ),
      trailing: IconButton(
        onPressed: () => Get.to(() => ProfileScreen()),
        icon: const Icon(Iconsax.edit, color: Colors.white),
      ),
    );
  }
}