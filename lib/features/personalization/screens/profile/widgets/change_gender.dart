import 'package:curesage/utils/constants/sizes.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/appbar/appbar.dart';
import '../../../../../data/repositories/user/update_gender_controller.dart';

class ChangeGender extends StatelessWidget implements PreferredSizeWidget {
  const ChangeGender({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.isRegistered<UpdateGenderController>()
        ? Get.find<UpdateGenderController>()
        : Get.put(UpdateGenderController());
    return Scaffold(
      appBar: CAppBar(
        title: Text("Change Gender"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(CSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Use your correct gender as healthcare is a sincere matter",
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: CSizes.spaceBtwSections,),
            Form(
              key: controller.updateGenderFormKey,
              child: Column(
                children: [
                  Obx(
                    ()=> DropdownButtonFormField<String>(
                      value: controller.gender.value,
                      decoration: const InputDecoration(label: Text("Gender")),
                      items: const [
                        DropdownMenuItem(value: "male", child: Text("Male")),
                        DropdownMenuItem(value: "female", child: Text("Female")),
                        DropdownMenuItem(value: "other", child: Text("Other")),
                      ],
                      onChanged: (value) {
                        controller.gender.value = value!;
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a gender';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: ()=> controller.updateGender(), child: const Text("Save")),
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
