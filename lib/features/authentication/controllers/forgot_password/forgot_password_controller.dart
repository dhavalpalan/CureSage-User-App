import 'package:curesage/data/repositories/authentication/authentication_repository.dart';
import 'package:curesage/features/authentication/screens/password_configuration/reset_password.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:curesage/utils/http/network_manager.dart';
import 'package:curesage/utils/loaders/loaders.dart';
import 'package:curesage/utils/popups/full_screen_loader.dart';
import 'package:flutter/cupertino.dart';
import 'package:get/get.dart';

class ForgotPasswordController extends GetxController{
  static ForgotPasswordController get instance => Get.find();

  final email = TextEditingController();
  GlobalKey<FormState> forgotPasswordFormKey = GlobalKey<FormState>();

  sendPasswordResetEmail() async{
    try{

      CFullScreenLoader.openLoadingDialog("Processing your request...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if(!isConnected){
        CFullScreenLoader.stopLoading();
        return;
      }

      if(!forgotPasswordFormKey.currentState!.validate()){
        CFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance.sendPasswordResetEmail(email.text.trim());

      CFullScreenLoader.stopLoading();
      
      CLoaders.successSnackBar(title: "Email sent", message: "Email link sent to reset your password.".tr);
      
      Get.to(()=> ResetPassword(email: email.text.trim()));
      
    }
    catch(e){
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

  resendPasswordResetEmail(String email) async{
    try{

      CFullScreenLoader.openLoadingDialog("Processing your request...", CImages.wait);

      final isConnected = await NetworkManager.instance.isConnected();
      if(!isConnected){
        CFullScreenLoader.stopLoading();
        return;
      }

      await AuthenticationRepository.instance.sendPasswordResetEmail(email);

      CFullScreenLoader.stopLoading();

      CLoaders.successSnackBar(title: ":Email sent", message: "Email link sent to reset your password.".tr);

    }
    catch(e){
      CFullScreenLoader.stopLoading();
      CLoaders.errorSnackBar(title: "Oh Snap!", message: e.toString());
    }
  }

}