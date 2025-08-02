import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';
import '../../../features/main/controllers/appointment/appointment_notification_controller.dart';
import '../../../features/main/screens/home/appointment_notification.dart';

class NotifCounterIcon extends StatelessWidget {
  const NotifCounterIcon({
    super.key, required this.onPressed, this.iconColor,
  });

  final VoidCallback onPressed;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AptNotificationController());

    return Stack(
      children: [
        IconButton(
          onPressed: () => Get.to(() => AptNotifications()),
          icon: Icon(Iconsax.notification, color: iconColor),
        ),
        Obx(() => controller.notificationCount.value > 0
            ? Positioned(
          right: 5,
          top: 4,
          child: Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(100),
            ),
            child: Center(
              child: Text(
                controller.notificationCount.value.toString(),
                style: const TextStyle(color: Colors.white, fontSize: 10),
              ),
            ),
          ),
        )
            : SizedBox()), // Hide red container if no notifications
      ],
    );
  }
}