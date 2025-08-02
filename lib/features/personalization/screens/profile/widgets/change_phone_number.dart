import 'package:curesage/data/repositories/user/update_phone_number.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/appbar/appbar.dart';
import '../../../../../utils/validators/validation.dart';

class ChangePhoneNumber extends StatelessWidget implements PreferredSizeWidget {
  const ChangePhoneNumber({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdatePhoneNumberController());
    return Scaffold(
      appBar: CAppBar(
        title: Text("Change Phone Number"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(CSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Enter your new phone number. As it will be used throughout the application.",
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: CSizes.spaceBtwSections,),
            Form(
              key: controller.updateNumberFormKey,
              child: Column(
                children: [
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: controller.phoneNumber,
                    validator: (value)=> CValidators.validatePhoneNumber(value),
                    expands: false,
                    decoration: const InputDecoration(label: Text("Phone Number")),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: ()=> controller.updatePhoneNumber(), child: const Text("Save")),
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
