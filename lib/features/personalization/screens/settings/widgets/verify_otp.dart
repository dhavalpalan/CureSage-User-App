// import 'package:curesage/features/personalization/screens/profile/widgets/change_phone_number.dart';
// import 'package:curesage/utils/constants/sizes.dart';
// import 'package:curesage/utils/loaders/loaders.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_otp_text_field/flutter_otp_text_field.dart';
// import 'package:get/get.dart';
//
// import '../../../../../common/widgets/appbar/appbar.dart';
// import '../../../../../data/repositories/authentication/authentication_repository.dart';
// import '../settings.dart';
//
// class VerifyOtpScreen extends StatelessWidget implements PreferredSizeWidget {
//   VerifyOtpScreen({super.key});
//   final RxString enteredOtp = "".obs;
//
//   @override
//   Widget build(BuildContext context) {
//     User? user;
//     return Scaffold(
//       appBar: CAppBar(
//         title: Text("Verify OTP"),
//         showBackArrow: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(CSizes.defaultSpace),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               "An OTP has been sent to your current phone number. Enter the OTP to enable Two Factor Authentication.",
//               style: Theme.of(context).textTheme.labelMedium,
//             ),
//             const SizedBox(height: CSizes.spaceBtwSections,),
//             Form(
//               child: Column(
//                 children: [
//                   OtpTextField(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     numberOfFields: 6,
//                     fillColor: Colors.black.withValues(alpha: 0.1),
//                     filled: true,
//                     onSubmit: (code){print("OTP is $code");},
//                   )
//                 ],
//               ),
//             ),
//             const SizedBox(height: CSizes.spaceBtwSections),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(onPressed: () async {
//                 bool isValid = await AuthenticationRepository.instance.verifyOtp(enteredOtp as String);
//                 if (isValid) {
//                   await AuthenticationRepository.instance.update2FAStatus(user!.uid, true);
//                   Get.offAll(() => SettingScreen());
//                 } else {
//                   CLoaders.errorSnackBar(title: "Invalid OTP");
//                 }
//               },
//                 child: Text("Verify"),
//               ),
//             )
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   // TODO: implement preferredSize
//   Size get preferredSize => throw UnimplementedError();
// }
