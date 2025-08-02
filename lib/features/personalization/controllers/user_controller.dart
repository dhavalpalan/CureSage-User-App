import 'package:curesage/data/repositories/authentication/authentication_repository.dart';
import 'package:curesage/data/repositories/user/user_repository.dart';
import 'package:curesage/features/authentication/screens/login/login.dart';
import 'package:curesage/features/personalization/models/user_model.dart';
import 'package:curesage/features/personalization/screens/profile/widgets/re_auth_login_form.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:curesage/utils/loaders/loaders.dart';
import 'package:curesage/utils/popups/full_screen_loader.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../utils/http/network_manager.dart';

class UserController extends GetxController {
  static UserController get instance => Get.find();

  final profileLoading = false.obs;
  Rx<UserModel> user = UserModel.empty().obs;
  final userRepository = Get.put(UserRepository());
  final verifyEmail = TextEditingController();
  final verifyPassword = TextEditingController();
  final hidePassword = false.obs;
  GlobalKey<FormState> reAuthFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    fetchUserRecord();
  }

  Future<void> fetchUserRecord() async {
    try {
      profileLoading.value = true;
      final user = await userRepository.fetchUserDetails();
      if (kDebugMode) {
        print("Fetched User: $user"); // Debugging statement
      }
      this.user(user);
    } catch (e) {
      if (kDebugMode) {
        print("Error fetching user: $e");
      }
      user(UserModel.empty());
    } finally {
      if (kDebugMode) {
        print("Profile loading status: $profileLoading");
      }
      profileLoading.value = false;
    }
  }

  Future<void> saveUserRecord(UserCredential? userCredentials) async {
    try {
      if (userCredentials != null) {
        final nameParts =
            UserModel.nameParts(userCredentials.user!.displayName ?? '');
        final username =
            UserModel.generateUsername(userCredentials.user!.displayName ?? '');

        final user = UserModel(
          id: userCredentials.user!.uid,
          firstname: nameParts[0],
          lastname: nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '',
          username: username,
          email: userCredentials.user!.email ?? '',
          phoneNumber: userCredentials.user!.phoneNumber ?? '',
          profilePicture: userCredentials.user!.photoURL ?? '',
          age: '',
          gender: ''
        );

        await userRepository.saveUserRecord(user);
      }
    } catch (e) {
      CLoaders.warningSnackBar(
          title: "Data not saved",
          message:
              "Something went wrong while saving your information. You can re-save your data in your profile");
    }
  }

  void deleteAccountWarningPopup() {
    Get.defaultDialog(
      contentPadding: const EdgeInsets.all(CSizes.md),
      title: "Delete account",
      middleText:
          "Are you sure you want to delete your account permanently? This action is not reversible and all of your data will be removed permanently.",
      confirm: ElevatedButton(
          onPressed: () async => deleteUserAccount(),
          style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              side: const BorderSide(color: Colors.red)),
          child: const Padding(
              padding: EdgeInsets.symmetric(horizontal: CSizes.lg),
              child: Text("Delete"))),
      cancel: TextButton(
          onPressed: () => Navigator.of(Get.overlayContext!).pop(),
          child: const Text("Cancel")),
    );
  }

  void deleteUserAccount() async{

    try{
      CFullScreenLoader.openLoadingDialog("Processing", CImages.wait);

      final auth = AuthenticationRepository.instance;
      final provider = auth.authUser!.providerData.map((e)=>e.providerId).first;
      if(provider.isNotEmpty){
        if(provider == 'password'){
          CFullScreenLoader.stopLoading();
          Get.to(()=> ReAuthLoginForm());
        }
      }
    }
    catch (e){
      CFullScreenLoader.stopLoading();
      CLoaders.warningSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

  Future<void> reAuthenticateEmailAndPassword() async {
    try{

      CFullScreenLoader.openLoadingDialog(
          "Loading...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if (!isConnected) {
        CFullScreenLoader.stopLoading();
        return;
      }

      if (!reAuthFormKey.currentState!.validate()) {
        CFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance.reAunthenticatewithEmailAndPassword(verifyEmail.text.trim(), verifyPassword.text.trim());
      await AuthenticationRepository.instance.deleteAccount();
      CFullScreenLoader.stopLoading();
      Get.offAll(()=> const LoginScreen());

    }
    catch(e){
      CFullScreenLoader.stopLoading();
      CLoaders.warningSnackBar(title: "Oh Snap!", message: e.toString());
    }

  }
}
