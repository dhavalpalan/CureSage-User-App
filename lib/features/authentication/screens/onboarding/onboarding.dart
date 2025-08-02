import 'package:curesage/features/authentication/screens/onboarding/widgets/onboarding_dot_navigation.dart';
import 'package:curesage/features/authentication/screens/onboarding/widgets/onboarding_next_button.dart';
import 'package:flutter/material.dart';
import 'package:curesage/features/authentication/screens/onboarding/widgets/onboarding_page.dart';
import 'package:curesage/features/authentication/screens/onboarding/widgets/onboarding_skip.dart';
import 'package:curesage/utils/constants/text_string.dart';
import 'package:get/get.dart';
import '../../../../utils/constants/image_strings.dart';
import '../../controllers/onboarding/onboarding_controller.dart';

class OnBoardingScreen extends StatelessWidget {
  const OnBoardingScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(OnBoardingController());
    return Scaffold(
        body: Stack(children: [
          // Scrollable Page

          PageView(
            controller: controller.pageController,
            onPageChanged: controller.updatePageIndicator,
            children: const [
              OnBoardingPage(
                  image: CImages.onBoarding1, title: CTexts.onBoardingText1),
              OnBoardingPage(
                  image: CImages.onBoarding2, title: CTexts.onBoardingText2),
              OnBoardingPage(
                  image: CImages.onBoarding3, title: CTexts.onBoardingText3),
            ],
          ),

          //Skip Button
          OnBoardingSkip(),

          //Dot Navigation
          OnBoardingDotNavigation(),

          //Circular button
          OnBoardingNextButton()
        ]));
  }
}


