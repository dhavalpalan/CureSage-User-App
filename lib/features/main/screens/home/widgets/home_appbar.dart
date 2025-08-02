import 'package:curesage/common/widgets/appbar/shimmer.dart';
import 'package:curesage/features/personalization/controllers/user_controller.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/appbar/appbar.dart';
import '../../../../../common/widgets/notifications/notif_menu_icon.dart';
import '../../../../../utils/constants/colors.dart';

class HomeAppBar extends StatelessWidget{
  const HomeAppBar({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserController());
    final darkMode= CHelperfunctions.isDarkMode(context);
    return CAppBar(
      title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Obx(()
              {
                if(controller.profileLoading.value){
                  return const CShimmerEffect(width: 30, height: 15);
                }
                else{
                  return Text(controller.user.value.fullName, style: Theme.of(context).textTheme.headlineMedium);
                }

              }
            ),

            Text("Feeling well today?",
                style: Theme.of(context).textTheme.labelSmall),

          ]),
      actions: [
        NotifCounterIcon(onPressed: (){}, iconColor: darkMode? CColors.white: CColors.black),
      ],
    );
  }

}