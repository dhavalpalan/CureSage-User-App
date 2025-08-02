import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/features/main/screens/home/widgets/section_heading.dart';
import 'package:curesage/features/personalization/controllers/user_controller.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/change_age.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/change_gender.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/change_name.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/change_phone_number.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/get_otp.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/profile_menu.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:curesage/utils/formatters/formatter.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ProfileScreen extends StatelessWidget implements PreferredSizeWidget{
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    return Scaffold(
      appBar: CAppBar(
        title: Text("Profile"),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: Column(
                        children: [
                          ClipOval(
                            child: Image.asset(
                              CImages.user, // Path to your image
                              width: 110,  // Diameter of the image
                              height: 110, // Diameter of the image
                              fit: BoxFit.cover, // Ensures the image is cropped correctly
                            ),
                          ),


                        ],
                      ),
                    ),

                    const SizedBox(height: 8),
                    // const Divider(),
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Profile Information', showActionButton: false),
                    const SizedBox(height: 16),

                    ProfileMenu(title: 'Name', value: controller.user.value.fullName, onPressed: ()=> Get.to(()=> const ChangeName()),),
                    ProfileMenu(title: 'Username', value: controller.user.value.username, onPressed: (){Clipboard.setData(ClipboardData(text:controller.user.value.username));}, icon: Iconsax.copy),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Personal Information', showActionButton: false),
                    const SizedBox(height: 16),
                    ProfileMenu(title: 'E-mail', value: controller.user.value.email, onPressed: (){Clipboard.setData(ClipboardData(text:controller.user.value.email));},icon: Iconsax.copy),
                    ProfileMenu(title: 'Phone number', value: CFormatter.formatPhoneNumber(controller.user.value.phoneNumber), onPressed:()=> Get.to(()=> const ChangePhoneNumber()),),
                    ProfileMenu(title: 'Age', value: controller.user.value.age, onPressed: ()=> Get.to(()=> const ChangeAge()),),
                    ProfileMenu(title: 'Gender', value: controller.user.value.gender??'', onPressed: ()=> Get.to(()=> const ChangeGender()),),
                    const SizedBox(height: 16),
                    const Divider(),
                    Center(
                      child: TextButton(onPressed: ()=>controller.deleteAccountWarningPopup(), child: Text("Close Account", style: TextStyle(color: Colors.red),)),
                    ),
                  ],
                )
            ),
          ],
        ),
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => throw UnimplementedError();

}