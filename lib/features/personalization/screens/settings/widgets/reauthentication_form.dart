// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:curesage/features/personalization/controllers/user_controller.dart';
// import 'package:curesage/features/personalization/screens/settings/widgets/verify_otp.dart';
// // import 'package:curesage/features/personalization/screens/security/biometric_auth_screen.dart';
// import 'package:curesage/utils/constants/sizes.dart';
// import 'package:curesage/utils/loaders/loaders.dart';
// import 'package:curesage/utils/validators/validation.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:iconsax/iconsax.dart';
//
// import '../../../../../common/widgets/appbar/appbar.dart';
// import '../../../../../data/repositories/authentication/authentication_repository.dart';
//
// class ReAuthenticateForm extends StatelessWidget {
//   const ReAuthenticateForm({Key? key}) : super(key: key);
//
//   @override
//   Widget build(BuildContext context) {
//     final controller = UserController.instance;
//     final email = TextEditingController();
//     final password = TextEditingController();
//     return Scaffold(
//       appBar: CAppBar(
//         title: const Text("Re-authenticate User"),
//         showBackArrow: true,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(CSizes.defaultSpace),
//         child: Form(
//           key: controller.reAuthFormKey,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               TextFormField(
//                 controller: email,
//                 validator: (value) => CValidators.validateEmail(value),
//                 decoration: const InputDecoration(
//                   prefixIcon: Icon(Iconsax.direct_right),
//                   label: Text("E-mail"),
//                 ),
//               ),
//
//               const SizedBox(height: CSizes.spaceBtwInputFields),
//
//               Obx(
//                     () => TextFormField(
//                   controller: password,
//                   validator: (value) => CValidators.validatePassword(value),
//                   obscureText: controller.hidePassword.value,
//                   decoration: InputDecoration(
//                     prefixIcon: const Icon(Iconsax.password_check),
//                     label: const Text('Password'),
//                     suffixIcon: IconButton(
//                       onPressed: () => controller.hidePassword.value =
//                       !controller.hidePassword.value,
//                       icon: Icon(controller.hidePassword.value
//                           ? Iconsax.eye_slash
//                           : Iconsax.eye),
//                     ),
//                   ),
//                 ),
//               ),
//
//               const SizedBox(height: CSizes.spaceBtwSections),
//
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: () async {
//                     bool success = await AuthenticationRepository.instance.reauthenticateUser(
//                       email.text,
//                       password.text,
//                     );
//
//                     final user = FirebaseAuth.instance.currentUser;
//
//                     if (success) {
//                       print("✅ Reauthentication Success");
//
//                       if (user != null) {
//                         print("User UID: ${user.uid}");
//                         print("User Email: ${user.email}");
//
//                         try {
//                           // Fetch user's document from Firestore
//                           final docSnapshot = await FirebaseFirestore.instance
//                               .collection('Users') // Replace with your collection name
//                               .doc(user.uid)
//                               .get();
//
//                           if (docSnapshot.exists) {
//                             String? phoneNumber = docSnapshot.get('PhoneNumber'); // Fetch phone number
//                             String formattedphoneNumber;
//                             if (phoneNumber!.isNotEmpty) {
//                               print("📞 Phone number fetched: $phoneNumber");
//
//                                 formattedphoneNumber = '+91$phoneNumber'; // Add country code if missing
//
//                               print("📞 Phone number formatted: $formattedphoneNumber");
//                               await AuthenticationRepository.instance.sendOtp(formattedphoneNumber);
//                               Get.to(() => VerifyOtpScreen());
//                             } else {
//                               print("⚠️ Phone number is empty");
//                               CLoaders.errorSnackBar(title: "Phone number not found. Please add a phone number.");
//                             }
//                           } else {
//                             print("⚠️ User document not found in Firestore");
//                             CLoaders.errorSnackBar(title: "User details not found. Please contact support.");
//                           }
//                         } catch (e) {
//                           print("❌ Error fetching user details: $e");
//                           CLoaders.errorSnackBar(title: "Error fetching user details.");
//                         }
//                       } else {
//                         print("❌ User is NULL");
//                         CLoaders.errorSnackBar(title: "Reauthentication failed. User not found.");
//                       }
//                     } else {
//                       print("❌ Reauthentication failed");
//                       CLoaders.errorSnackBar(title: "Reauthentication failed");
//                     }
//                   },
//                   child: const Text('Verify'),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
//
