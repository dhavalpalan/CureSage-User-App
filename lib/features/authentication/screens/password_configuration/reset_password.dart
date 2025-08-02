import 'package:curesage/features/authentication/controllers/forgot_password/forgot_password_controller.dart';
import 'package:curesage/features/authentication/screens/login/login.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../utils/helpers/helper_functions.dart';

class ResetPassword extends StatelessWidget {
  const ResetPassword({super.key, required this.email});

  final String email;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        actions: [IconButton(onPressed:()=> Get.back(), icon: const Icon(CupertinoIcons.clear))],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            children: [
              Image(
                image: AssetImage(CImages.receive_otp),
                width: CHelperfunctions.screenWidth() * 0.60,
              ),

              const SizedBox(height: 32.0),

              Text(email,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16.0),

              Text('Password Reset e-mail Sent',
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 16.0),

              Text("Your account security is out priority! We've sent a secure link to change your password",
                  style: Theme.of(context).textTheme.labelMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 32.0),

              SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                      onPressed: ()=> Get.offAll(()=> LoginScreen()) ,
                      child: Text('Done')
                  )
              ),
              const SizedBox(height: 16.0),

              SizedBox(
                  width: double.infinity,
                  child: TextButton(
                      onPressed: ()=> ForgotPasswordController.instance.resendPasswordResetEmail(email),
                      child: Text('Resend email')
                  )
              ),
            ],
          ),
        ),
      ),
    );
  }
}
