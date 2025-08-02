import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/features/main/screens/appointment/appointment_date_time.dart';
import 'package:curesage/utils/validators/validation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:iconsax/iconsax.dart';

import '../../../../utils/constants/sizes.dart';
import '../../controllers/appointment/appointment_controller.dart';

class AppointmentForm extends StatelessWidget implements PreferredSizeWidget {
  const AppointmentForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(
        title: const Text('Schedule New Appointment'),
        showBackArrow: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: aptForm(),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class aptForm extends StatelessWidget {
  final controller = Get.put(AppointmentController());

  aptForm({super.key});

  @override
  Widget build(BuildContext context) {
    return Form(
      key: controller.appointmentFormKey,
      child: Column(
        children: [
          // Checkbox Selection for "For Myself" and "For Someone Else"
          Row(
            children: [
              Obx(() => Checkbox(
                value: controller.isForSelf.value,
                onChanged: (value) {
                  if (value == true) {
                    controller.isForSelf.value = true;
                    controller.fetchUserData(); // Repopulate default data
                  }
                },
              )),
              const Text('For Myself'),
              const SizedBox(width: CSizes.spaceBtwInputFields),

              Obx(() => Checkbox(
                value: !controller.isForSelf.value,
                onChanged: (value) {
                  controller.isForSelf.value = false;
                  controller.clearFormFields();
                },
              )),
              const Text('For Someone Else'),
            ],
          ),
          const SizedBox(height: 16.0),

          const SizedBox(height: 16.0),

          // First Name & Last Name Fields
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  validator: (value)=> CValidators.validateEmptyText("First Name", value),
                  controller: controller.fname,
                  decoration: const InputDecoration(
                      label: Text('First Name'), prefixIcon: Icon(Iconsax.user)),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: TextFormField(
                  validator: (value)=> CValidators.validateEmptyText("First Name", value),
                  controller: controller.lname,
                  decoration: const InputDecoration(
                      label: Text('Last Name'), prefixIcon: Icon(Iconsax.user)),
                ),
              ),
            ],
          ),

          const SizedBox(height: 16.0),

          // Phone Number
          TextFormField(
            validator: (value)=> CValidators.validatePhoneNumber(value),
            controller: controller.phoneNumber,
            decoration: const InputDecoration(
                label: Text('Phone no.'), prefixIcon: Icon(Iconsax.call)),
          ),

          const SizedBox(height: 16.0),

          // Age & Gender Dropdown
          Row(
            children: [
              Expanded(
                child: TextFormField(
                  validator: (value)=> CValidators.validateAge(value),
                  controller: controller.age,
                  decoration: const InputDecoration(label: Text('Age')),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: DropDownMenu(selectedValue: controller.gender),
              ),
            ],
          ),

          const SizedBox(height: 16.0),

          // Address Field
          TextFormField(
            controller: controller.address,
            validator: (value)=> CValidators.validateEmptyText("Address", value),
            decoration: const InputDecoration(
                label: Text('Address'), prefixIcon: Icon(Iconsax.user_edit)),
          ),

          const SizedBox(height: 32.0),

          // Next Button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
                onPressed: () async {
                  if (!controller.appointmentFormKey.currentState!.validate()) {
                    return; // Stop if validation fails
                  }

                  print("Next button clicked!");

                  if (!controller.isForSelf.value) {
                    print("For Someone Else selected, saving patient data...");
                    await controller.savePatientData();
                  }

                  print("Navigating to next screen...");
                  Get.to(() => AptDateTime());
                },

                child: const Text('Next')),
          ),
        ],
      ),
    );
  }
}

class DropDownMenu extends StatelessWidget {
  final RxnString selectedValue;

  const DropDownMenu({super.key, required this.selectedValue});

  @override
  Widget build(BuildContext context) {
    return Obx(() => DropdownButtonFormField<String>(
      value: selectedValue.value, // Use RxnString value
      hint: const Text('Select Gender'),
      items: const [
        DropdownMenuItem(value: 'male', child: Text('Male')), // Match exact values
        DropdownMenuItem(value: 'female', child: Text('Female')),
        DropdownMenuItem(value: 'other', child: Text('Other')),
      ],
      onChanged: (newValue) {
        selectedValue.value = newValue; // Update RxnString value
      },
      validator: (value) {
        if (value == null) {
          return 'Please select an option';
        }
        return null;
      },
    ));
  }
}