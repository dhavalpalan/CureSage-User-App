import 'package:curesage/data/repositories/user/update_name_controller.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../../common/widgets/appbar/appbar.dart';

class ChangeName extends StatelessWidget implements PreferredSizeWidget {
  const ChangeName({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdateNameController());
    return Scaffold(
      appBar: CAppBar(
        title: Text("Change name"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(CSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Use real name for easy verification. This name will appear on several pages.",
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: CSizes.spaceBtwSections,),
            Form(
              key: controller.updateNameFormKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: controller.fname,
                    validator: (value)=> CValidators.validateEmptyText("First name", value),
                    expands: false,
                    decoration: const InputDecoration(label: Text("First name"), prefixIcon: Icon(Iconsax.user)),
                  ),
                  const SizedBox(height: CSizes.spaceBtwInputFields),
                  TextFormField(
                    controller: controller.lname,
                    validator: (value)=> CValidators.validateEmptyText("Last name", value),
                    expands: false,
                    decoration: const InputDecoration(label: Text("Last name"), prefixIcon: Icon(Iconsax.user)),
                  ),

                ],
              ),
            ),
            const SizedBox(height: CSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: ()=> controller.updateName(), child: const Text("Save")),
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
