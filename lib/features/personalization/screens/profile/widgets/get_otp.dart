import 'package:curesage/features/personalization/screens/profile/widgets/change_phone_number.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
import 'package:get/get.dart';

import '../../../../../common/widgets/appbar/appbar.dart';

class GetOtp extends StatelessWidget implements PreferredSizeWidget {
  const GetOtp({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(
        title: Text("Verify OTP"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(CSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "An OTP has been sent to your current phone number. Enter the OTP to change your phone number.",
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: CSizes.spaceBtwSections,),
            Form(
              child: Column(
                children: [
                  OtpTextField(
                    mainAxisAlignment: MainAxisAlignment.center,
                    numberOfFields: 6,
                    fillColor: Colors.black.withValues(alpha: 0.1),
                    filled: true,
                    onSubmit: (code){print("OTP is $code");},
                  )
                ],
              ),
            ),
            const SizedBox(height: CSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: ()=> Get.to(()=> ChangePhoneNumber()), child: const Text("Verify")),
            )
          ],
        ),
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => throw UnimplementedError();
}
