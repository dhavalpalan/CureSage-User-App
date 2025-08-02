import 'package:curesage/data/repositories/authentication/authentication_repository.dart';
import 'package:curesage/data/repositories/user/user_repository.dart';
import 'package:curesage/features/authentication/screens/signup/verify_email.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:curesage/utils/loaders/loaders.dart';
import 'package:curesage/utils/popups/full_screen_loader.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

import '../../../../utils/http/network_manager.dart';
import '../../../personalization/models/user_model.dart';

class SignupController extends GetxController {
  static SignupController get instance => Get.find();

  final fname = TextEditingController();
  final lname = TextEditingController();
  final username = TextEditingController();
  final email = TextEditingController();
  final phoneNumber = TextEditingController();
  final age = TextEditingController();
  final password = TextEditingController();
  final gender = RxnString();
  final hidePassword = true.obs;
  final privacyPolicy = true.obs;
  GlobalKey<FormState> signupFormKey = GlobalKey<FormState>();

  void signup() async {
    try {
      CFullScreenLoader.openLoadingDialog(
          "We are processing your information...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!signupFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!privacyPolicy.value) {
        CLoaders.errorSnackBar(
            title: "Accept Privacy Policy",
            message:
            "In order to create account you must accept Privacy Policy & Terms of use"
        );
        CFullScreenLoader.stopLoading();
        return;
      }

      if (gender.value == null) {
        CFullScreenLoader.stopLoading();
        CLoaders.errorSnackBar(
            title: "Select Gender",
            message: "Please select your gender before signing up");
        CFullScreenLoader.stopLoading();
        return;
      }

      final userCredential = await AuthenticationRepository.instance
          .registerWithEmailAndPassword(
          email.text.trim(), password.text.trim());

      final newUser = UserModel(
          id: userCredential.user!.uid,
          firstname: fname.text.trim(),
          lastname: lname.text.trim(),
          username: "cs_${username.text.trim()}",
          email: email.text.trim(),
          phoneNumber: phoneNumber.text.trim(),
          profilePicture: '',
          age: age.text.trim(),
          gender: gender.value,
      );

      final userRepository = Get.put(UserRepository());
      await userRepository.saveUserRecord(newUser);

      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: "Congratulations", message: "Your account has been created! Verify email to continue");

      Get.to(()=> VerifyEmail(email: email.text.trim()));

    } catch (e) {
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }
}
