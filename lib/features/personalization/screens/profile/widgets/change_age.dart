import 'package:curesage/data/repositories/user/update_age_controller.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../../common/widgets/appbar/appbar.dart';

class ChangeAge extends StatelessWidget implements PreferredSizeWidget {
  const ChangeAge({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UpdateAgeController());
    return Scaffold(
      appBar: CAppBar(
        title: Text("Change Age"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(CSizes.defaultSpace),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Use your correct age as healthcare is a sincere matter",
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: CSizes.spaceBtwSections,),
            Form(
              key: controller.updateAgeFormKey,
              child: Column(
                children: [
                  TextFormField(
                    keyboardType: TextInputType.number,
                    controller: controller.age,
                    validator: (value)=> CValidators.validateAge(value),
                    expands: false,
                    decoration: const InputDecoration(label: Text("Age")),
                  ),
                ],
              ),
            ),
            const SizedBox(height: CSizes.spaceBtwSections),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(onPressed: ()=> controller.updateAge(), child: const Text("Save")),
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
