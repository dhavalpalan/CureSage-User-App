import 'package:curesage/common/styles/spacing_style.dart';
import 'package:flutter/material.dart';
import '../../../utils/helpers/helper_functions.dart';

class SuccessScreen1 extends StatelessWidget {
  const SuccessScreen1(
      {super.key,
      required this.image,
      required this.title,
      required this.subtitle,
      required this.onPressed});

  final String image, title, subtitle;
    final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        body: SingleChildScrollView(
      child: Padding(
        padding: CSpacingStyle.paddingWithAppBarHeight * 2,
        child: Column(
          children: [
            Image(
              image: AssetImage(image),
              width: CHelperfunctions.screenWidth() * 0.60,
            ),

            const SizedBox(height: 32.0),

            Text(title,
                style: Theme.of(context).textTheme.headlineMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 16.0),

            Text(subtitle,
                style: Theme.of(context).textTheme.labelMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 32.0),

            SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                    onPressed: onPressed,
                    child: Text('Continue'))),
          ],
        ),
      ),
    ));
  }
}
