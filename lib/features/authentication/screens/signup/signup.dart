import 'package:curesage/common/widgets/login_signup/form_divider.dart';
import 'package:curesage/common/widgets/login_signup/google_button.dart';
import 'package:curesage/features/authentication/screens/signup/widgets/signup_form.dart';
import 'package:flutter/material.dart';

class SignupScreen extends StatelessWidget {
  const SignupScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(),
        body: SingleChildScrollView(
          child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Let's create your account",
                      style: Theme
                          .of(context)
                          .textTheme
                          .headlineMedium),
                  const SizedBox(height: 32.0),
                  SignupForm(),
                ],
              )),
        ));
  }
}


