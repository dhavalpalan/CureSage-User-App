import 'package:curesage/features/personalization/controllers/user_controller.dart';
import 'package:curesage/utils/constants/sizes.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../../common/widgets/appbar/appbar.dart';

class ReAuthLoginForm extends StatelessWidget implements PreferredSizeWidget{
  const ReAuthLoginForm({Key? key}): super(key: key);

  @override
  Widget build(BuildContext context) {
    final controller = UserController.instance;
    return Scaffold(
      appBar: CAppBar(
        title: Text("Re-authenticate user"),
        showBackArrow: true,
      ),

      body: Padding(
        padding: EdgeInsets.all(CSizes.defaultSpace),
        child: Form(
          key: controller.reAuthFormKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: controller.verifyEmail,
                validator:(value)=> CValidators.validateEmail(value),
                decoration: const InputDecoration(prefixIcon: Icon(Iconsax.direct_right), label: Text("E-mail")),
              ),

              const SizedBox(height: CSizes.spaceBtwInputFields,),

              Obx(
                ()=> TextFormField(
                  controller: controller.verifyPassword,
                  validator: (value)=> CValidators.validatePassword(value),
                  obscureText: controller.hidePassword.value,
                  decoration: InputDecoration(
                      prefixIcon: Icon(Iconsax.password_check),
                      label: Text('Password'),
                      suffixIcon: IconButton(onPressed: ()=> controller.hidePassword.value = !controller.hidePassword.value,
                        icon: Icon(controller.hidePassword.value ? Iconsax.eye_slash: Iconsax.eye),)
                  ),
                ),
              ),

              const SizedBox(height: CSizes.spaceBtwSections,),

              SizedBox(width: double.infinity,
                child: ElevatedButton(
                    onPressed: ()=> controller.reAuthenticateEmailAndPassword(), child: Text('Verify')),),

            ],
          ),
        ),
      ),
    );
  }

  @override
  // TODO: implement preferredSize
  Size get preferredSize => throw UnimplementedError();
}
