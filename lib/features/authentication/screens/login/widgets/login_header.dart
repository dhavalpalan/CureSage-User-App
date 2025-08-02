import 'package:flutter/material.dart';

import '../../../../../utils/constants/image_strings.dart';
import '../../../../../utils/constants/text_string.dart';

class LoginHeader extends StatelessWidget {
  const LoginHeader({
    super.key,
    required this.dark,
  });

  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Image(
            height: 150,
            image: AssetImage(
                dark ? CImages.darkAppLogo : CImages.lightAppLogo)
        ),
        Text(CTexts.loginTitle, style: Theme
            .of(context)
            .textTheme
            .headlineMedium),
        const SizedBox(height: 8.0),
        Text(CTexts.loginSubtitle, style: Theme
            .of(context)
            .textTheme
            .bodyMedium),
      ],
    );
  }
}