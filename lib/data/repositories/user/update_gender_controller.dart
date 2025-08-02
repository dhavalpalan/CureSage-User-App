import 'package:curesage/data/repositories/user/user_repository.dart';
import 'package:curesage/features/personalization/controllers/user_controller.dart';
import 'package:curesage/features/personalization/screens/profile/profile.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/constants/image_strings.dart';
import '../../../utils/http/network_manager.dart';
import '../../../utils/loaders/loaders.dart';
import '../../../utils/popups/full_screen_loader.dart';

class UpdateGenderController extends GetxController{
  static UpdateGenderController get instance => Get.find();

  final gender = ''.obs;
  final userController = UserController.instance;
  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> updateGenderFormKey = GlobalKey<FormState>();


  @override
  void onInit() {
    initializeNames();
    super.onInit();
  }

  Future<void> initializeNames() async{
    gender.value = userController.user.value.gender ?? '';
  }

  void updateGender() async{

    try {
      CFullScreenLoader.openLoadingDialog(
          "We are updating your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!updateGenderFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      Map<String, dynamic> updateData = {"Gender": gender.value};
      await userRepository.updateSingleField(updateData);

      // Update the reactive gender value in the user controller
      userController.user.value.gender = gender.value;
      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: "Congratulations", message: "Your gender has been updated.");

      Get.offUntil(
        MaterialPageRoute(builder: (context) => const ProfileScreen()),
            (route) => route.isFirst, // Ensures it clears all previous screens except Settings
      );

    }
    catch (e) {
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

}
