import 'package:curesage/features/authentication/controllers/forgot_password/forgot_password_controller.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class ForgotPassword extends StatelessWidget {
  const ForgotPassword({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ForgotPasswordController());
    return Scaffold(
        appBar: AppBar(),
        body: Padding(
          padding: EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Forgot Password',
                  style:Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center),

              const SizedBox(height: 16.0),

              Text("Don't worry we got you covered. Humans forget things sometimes.",
                  style: Theme.of(context).textTheme.labelMedium,
                  textAlign: TextAlign.center),
              const SizedBox(height: 64.0),

              Form(
                key: controller.forgotPasswordFormKey,
                child: TextFormField(
                  controller: controller.email,
                  validator: CValidators.validateEmail,
                  decoration: InputDecoration(
                    label: Text('E-mail'),
                    prefixIcon: Icon(Iconsax.direct_right),
                  ),
                ),
              ),
              const SizedBox(height: 32.0),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(onPressed: ()=> controller.sendPasswordResetEmail(), child: Text("Submit")),
              )

            ],
          ),
        )
    );
  }
}
