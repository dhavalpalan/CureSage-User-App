import 'package:curesage/features/authentication/controllers/signup/signup_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/rx_flutter/rx_obx_widget.dart';
import '../../../../../utils/constants/colors.dart';
import '../../../../../utils/helpers/helper_functions.dart';

class TermsConditions extends StatelessWidget {
  const TermsConditions({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final controller = SignupController.instance;
    final dark = CHelperfunctions.isDarkMode(context);
    return Row(
      children: [
        SizedBox(
            height: 24,
            width: 24,
            child: Obx(
              () => Checkbox(
                  value: controller.privacyPolicy.value,
                  onChanged: (value) => controller.privacyPolicy.value =
                      !controller.privacyPolicy.value),
            )),
        const SizedBox(width: 16.0),
        Text.rich(TextSpan(children: [
          TextSpan(
              text: 'I agree to', style: Theme.of(context).textTheme.bodySmall),
          TextSpan(
              text: ' Privacy Policy',
              style: Theme.of(context).textTheme.bodyMedium!.apply(
                    color: dark ? Color(0xff3677fe) : Color(0xff3677fe),
                    decoration: TextDecoration.underline,
                    decorationColor: dark ? CColors.white : CColors.primary,
                  )),
          TextSpan(text: ' and', style: Theme.of(context).textTheme.bodySmall),
          TextSpan(
              text: ' Terms of use',
              style: Theme.of(context).textTheme.bodyMedium!.apply(
                    color: dark ? Color(0xff3677fe) : Color(0xff3677fe),
                    decoration: TextDecoration.underline,
                    decorationColor: dark ? CColors.white : CColors.primary,
                  )),
        ]))
      ],
    );
  }
}
