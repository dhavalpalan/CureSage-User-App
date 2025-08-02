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

class UpdatePhoneNumberController extends GetxController{
  static UpdatePhoneNumberController get instance => Get.find();

  final phoneNumber = TextEditingController();
  final userController = UserController.instance;
  final userRepository = Get.put(UserRepository());
  GlobalKey<FormState> updateNumberFormKey = GlobalKey<FormState>();
  late String verificationId;

  @override
  void onInit() {
    initializeNames();
    super.onInit();
  }

  Future<void> initializeNames() async{
    phoneNumber.text = userController.user.value.phoneNumber;
  }

  void updatePhoneNumber() async{

    try {
      CFullScreenLoader.openLoadingDialog(
          "We are updating your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!updateNumberFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      Map<String, dynamic>name = {"PhoneNumber": phoneNumber.text.trim()};
      await userRepository.updateSingleField(name);

      userController.user.value.phoneNumber = phoneNumber.text.trim();

      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: "Congratulations", message: "Your phone number has been updated.");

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
