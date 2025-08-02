import 'package:curesage/data/repositories/authentication/authentication_repository.dart';
import 'package:curesage/features/authentication/controllers/signup/verify_email_controller.dart';
import 'package:curesage/utils/constants/image_strings.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';


class VerifyEmail extends StatelessWidget {
  const VerifyEmail({super.key, this.email});

  final String? email;

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(VerifyEmailController());
    return Scaffold(
        appBar: AppBar(
          actions: [
            IconButton(
                onPressed: () => AuthenticationRepository.instance.logout(),
                icon: const Icon(CupertinoIcons.clear)),
          ],
          automaticallyImplyLeading: false,
        ),
        body: SingleChildScrollView(
            child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    Image(
                      image: const AssetImage(CImages.receive_otp),
                      width: CHelperfunctions.screenWidth() * 0.60,
                    ),
                    const SizedBox(height: 32.0),
                    Text('Verify your E-mail!',
                        style: Theme.of(context).textTheme.headlineMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16.0),
                    Text(email ?? '',
                        style: Theme.of(context).textTheme.labelLarge,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 16.0),
                    Text(
                        'Congratulations! Your account awaits E-mail verification to start using the application to book appointments & maintain medical history so that you never loose any of it.',
                        style: Theme.of(context).textTheme.labelMedium,
                        textAlign: TextAlign.center),
                    const SizedBox(height: 32.0),
                    SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                            onPressed: controller.checkEmailVerificationStatus,
                            child: Text('Continue')
                        ),
                    ),
                    const SizedBox(height: 16.0),
                    SizedBox(
                        width: double.infinity,
                        child: TextButton(
                            onPressed: () => controller.sendEmailVerification(), child: Text('Resend E-mail'))),
                  ],
                ))));
  }
}
