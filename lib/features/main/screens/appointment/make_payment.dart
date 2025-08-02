// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import 'package:upi_india/upi_app.dart';
// import 'package:upi_pay/upi_pay.dart';
//
// class MakePayment extends StatefulWidget {
//   final Map<String, dynamic> appointmentData;
//   const MakePayment({super.key, required this.appointmentData});
//
//   @override
//   State<MakePayment> createState() => _MakePaymentState();
// }
//
// class _MakePaymentState extends State<MakePayment> {
//   final FirebaseFirestore _firestore = FirebaseFirestore.instance;
//   List<UpiApp>? upiApps;
//   final upiPay = UpiPay();
//
//   @override
//   void initState() {
//     super.initState();
//     _fetchUpiApps();
//   }
//
//   Future<void> _fetchUpiApps() async {
//     try {
//       final List<ApplicationMeta> appMetaList =  upiPay.getInstalledUpiApps();
//       final apps = appMeta.upiApplication.getAppName();
//       setState(() {
//         upiApps = apps;
//       });
//     } catch (error) {
//       Get.snackbar("Error", "Failed to fetch UPI apps: $error");
//     }
//   }
//
//   // Initiate a UPI transaction
//   Future<void> initiateTransaction(UpiApp app) async {
//     final transactionRefId = "appointment_${DateTime.now().millisecondsSinceEpoch}";
//     try {
//       final upiPay = UpiPay();
//       final response = await upiPay.initiateTransaction(
//         app: app,// Receiver UPI ID
//         receiverName: "Dhaval Palan", // Receiver Name
//         transactionRef: transactionRefId, // Unique transaction reference ID
//         transactionNote: "Payment for Appointment", // Transaction note
//         amount: "50.00",
//         receiverUpiAddress: 'dhavalpalan68@okhdfc', // Payment amount
//       );
//
//       handleTransaction(response, transactionRefId);
//     } catch (e) {
//       Get.snackbar("Error", "Transaction initiation failed: $e");
//     }
//   }
//
//   // Handle the transaction response
//   Future<void> handleTransaction(UpiTransactionResponse response, String transactionRefId) async {
//     if (response.status == UpiTransactionStatus.success) {
//       String? transactionId = response.txnId;
//       String patientId = widget.appointmentData['patientId'];
//       DateTime appointmentDate = widget.appointmentData['appointmentDate'];
//       String appointmentTime = widget.appointmentData['appointmentTime'];
//
//       // Store transaction details
//       await _firestore.collection('Transactions').doc(transactionId).set({
//         'transactionId': transactionId,
//         'patientId': patientId,
//         'amount': 50.00,
//         'timestamp': FieldValue.serverTimestamp(),
//         'status': 'Success',
//       });
//
//       // Store appointment details with transaction ID as a foreign key
//       await _firestore.collection('Appointments').doc(transactionId).set({
//         'id': transactionId,
//         'patientId': patientId,
//         'doctorId': "doctor123", // Replace with actual doctor ID
//         'date': appointmentDate,
//         'time': appointmentTime,
//         'transactionId': transactionId,
//       });
//
//       // Show success message and navigate to home screen
//       Get.snackbar("Success", "Your appointment is confirmed!");
//       Get.offAllNamed('/home'); // Adjust navigation route based on your setup
//     } else {
//       Get.snackbar(
//         "Payment Failed",
//         response.status == UpiTransactionStatus.failure
//             ? "Transaction was not successful."
//             : "Transaction was cancelled.",
//       );
//     }
//   }
//
//   // Display available UPI apps
//   Widget displayUpiApps() {
//     if (upiApps == null) {
//       return const Center(child: CircularProgressIndicator());
//     } else if (upiApps!.isEmpty) {
//       return const Center(
//         child: Text("No UPI apps found on this device."),
//       );
//     } else {
//       return Wrap(
//         spacing: 10,
//         runSpacing: 10,
//         children: upiApps!.map((UpiApp app) {
//           return GestureDetector(
//             onTap: () => initiateTransaction(app),
//             child: Container(
//               height: 100,
//               width: 100,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Image.memory(
//                     app.icon,
//                     height: 60,
//                     width: 60,
//                   ),
//                   Text(app.name, textAlign: TextAlign.center),
//                 ],
//               ),
//             ),
//           );
//         }).toList(),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: const Text("Make Payment")),
//       body: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           children: [
//             const Text(
//               "Select a UPI app to make payment:",
//               style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
//             ),
//             const SizedBox(height: 20),
//             displayUpiApps(),
//           ],
//         ),
//       ),
//     );
//   }
// }
