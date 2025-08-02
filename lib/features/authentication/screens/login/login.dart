import 'package:curesage/common/styles/spacing_style.dart';
import 'package:curesage/features/authentication/screens/login/widgets/login_form.dart';
import 'package:curesage/features/authentication/screens/login/widgets/login_header.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';

import '../../../../common/widgets/login_signup/form_divider.dart';
import '../../../../common/widgets/login_signup/google_button.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final dark = CHelperfunctions.isDarkMode(context);

    return Scaffold(
      body: SingleChildScrollView(
          child: Padding(
            padding: CSpacingStyle.paddingWithAppBarHeight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children:[ LoginHeader(dark: dark),
                LoginForm(),
              ],


            ),


          )
      ),
    );
  }
}

