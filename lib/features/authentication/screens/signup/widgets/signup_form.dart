import 'package:curesage/features/authentication/controllers/signup/signup_controller.dart';
import 'package:curesage/features/authentication/screens/signup/widgets/terms_conditions.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

class SignupForm extends StatelessWidget {
  final ValueNotifier<String?> _selectedValue = ValueNotifier<String?>(null);
  SignupForm({
    super.key,
  });



  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SignupController());
    return Form(
      key: controller.signupFormKey,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller.fname,
                  validator: (value)=> CValidators.validateEmptyText("First name", value),
                  expands: false,
                  decoration: const InputDecoration(
                      label: Text('First Name'),
                      prefixIcon: Icon(Iconsax.user)),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: TextFormField(
                  controller: controller.lname,
                  validator: (value)=> CValidators.validateEmptyText("Last name", value),
                  expands: false,
                  decoration: const InputDecoration(
                      label: Text('Last Name'),
                      prefixIcon: Icon(Iconsax.user)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16.0),

          TextFormField(
            controller: controller.username,
            validator: (value)=> CValidators.validateEmptyText("Username", value),
            expands: false,
            decoration: const InputDecoration(
                label: Text('Username'),
                prefixIcon: Icon(Iconsax.user_edit)),
          ),

          const SizedBox(height: 16.0),

          TextFormField(
            controller: controller.email,
            validator: (value)=> CValidators.validateEmail(value),
            expands: false,
            decoration: const InputDecoration(
                label: Text('Email'),
                prefixIcon: Icon(Iconsax.direct)),
          ),

          const SizedBox(height: 16.0),

          TextFormField(
            controller: controller.phoneNumber,
            validator: (value)=> CValidators.validatePhoneNumber(value),
            expands: false,
            decoration: const InputDecoration(
                label: Text('Phone number'),
                prefixIcon: Icon(Iconsax.call)),
          ),

          const SizedBox(height: 16.0),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: controller.age,
                  validator: (value)=> CValidators.validateAge(value),
                  expands: false,
                  decoration: const InputDecoration(
                      label: Text('Age'),
                      prefixIcon: Icon(Iconsax.user4)),
                ),
              ),

              const SizedBox(width: 16.0),

              Expanded(
                child: DropDownMenu(selectedValue: _selectedValue),
              ),
            ],
          ),


          const SizedBox(height: 16.0),
          Obx(
            ()=> TextFormField(
              controller: controller.password,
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

          const SizedBox(height: 32.0),

          const TermsConditions(),

          const SizedBox(height:32.0),

          SizedBox(width: double.infinity,
            child: ElevatedButton(
                onPressed: ()=> controller.signup(), child: Text('Create Account')),),


        ],
      ),
    );
  }
}

class DropDownMenu extends StatelessWidget {
  const DropDownMenu({
    super.key,
    required ValueNotifier<String?> selectedValue,
  }) : _selectedValue = selectedValue;

  final ValueNotifier<String?> _selectedValue;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SignupController>();
    return ValueListenableBuilder<String?>(
      valueListenable: _selectedValue,
      builder: (context, value, child) {
        return DropdownButtonFormField<String>(
          value: value,
          hint: Text('Select Gender'),
          items: [
            DropdownMenuItem(
              value: 'male',
              child: Text('Male'),
            ),
            DropdownMenuItem(
              value: 'female',
              child: Text('Female'),
            ),
            DropdownMenuItem(
              value: 'other',
              child: Text('Other'),
            ),
          ],
          onChanged: (newValue) {
            _selectedValue.value = newValue;
            controller.gender.value = newValue;
          },
          validator: (value) {
            if (value == null) {
              return 'Please select an option';
            }
            return null;
          },
        );
      },
    );
  }
}