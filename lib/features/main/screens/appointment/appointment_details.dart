import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:curesage/utils/loaders/loaders.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/appbar/appbar.dart';
import '../../../../data/repositories/main/appointment_repository.dart';
import '../../controllers/appointment/appointment_controller.dart';
import '../../models/appointment_model.dart';
import '../home/home.dart';
import '../notifications/notification_service.dart';

class AptDetails extends StatelessWidget implements PreferredSizeWidget {
  final Map<String, dynamic> appointmentData;

  const AptDetails({super.key, required this.appointmentData});

  @override
  Widget build(BuildContext context) {
    // Extract passed data
    final patientName = appointmentData['patientName'] ?? 'Unknown';
    final patientAge = appointmentData['patientAge'] ?? 'N/A';
    final patientGender = appointmentData['patientGender'] ?? 'N/A';


    // Convert DateTime to String
    final appointmentDate = (appointmentData['appointmentDate'] as DateTime).toLocal();

    // Ensure appointmentTime is a TimeOfDay
    final appointmentTime = appointmentData['appointmentTime'] is TimeOfDay
        ? appointmentData['appointmentTime'] as TimeOfDay
        : TimeOfDay(hour: 0, minute: 0); // Default to midnight if it's not TimeOfDay

    // Format date string
    final appointmentDateString = "${appointmentDate.day}/${appointmentDate.month}/${appointmentDate.year}";

    // Format TimeOfDay to string
    String formatTime(TimeOfDay time) {
      final now = DateTime.now();
      final formattedTime = DateFormat.Hm().format(DateTime(now.year, now.month, now.day, time.hour, time.minute));
      return formattedTime;
    }

    return Scaffold(
      appBar: CAppBar(
        title: Text("Appointment Details"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView( // Added for scrollability
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                patientName,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              SizedBox(height: 8),
              Text('$patientAge Years: $patientGender'),
              SizedBox(height: 16),
              Text(
                '$appointmentDateString: ${formatTime(appointmentTime)}',
                style: Theme.of(context).textTheme.labelLarge,
              ),
              SizedBox(height: 16),
              SizedBox(
                width: CHelperfunctions.screenWidth(),
                child: DataTable(
                  columns: const <DataColumn>[
                    DataColumn(label: Text('Date', style: TextStyle(fontStyle: FontStyle.italic))),
                    DataColumn(label: Text('Time', style: TextStyle(fontStyle: FontStyle.italic), textAlign: TextAlign.right)),
                    DataColumn(label: Text('Type', style: TextStyle(fontStyle: FontStyle.italic), textAlign: TextAlign.right)),
                  ],
                  rows: <DataRow>[
                    DataRow(
                      cells: <DataCell>[
                        DataCell(Text(appointmentDateString)),
                        DataCell(Text(formatTime(appointmentTime), textAlign: TextAlign.right)),
                        DataCell(Text('Online', textAlign: TextAlign.right)),  // Replace 'Online' if needed
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 32),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Consultation Charge', style: TextStyle(fontWeight: FontWeight.w500)),
                      Text('₹50'),  // Replace with dynamic charge if needed
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Divider(thickness: 1),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Total Amount', style: TextStyle(fontWeight: FontWeight.bold)),
                      Text('₹50', style: TextStyle(fontWeight: FontWeight.bold)), // Replace with total amount
                    ],
                  ),
                ],
              ),
              SizedBox(height: 24),

              const SizedBox(height: 32),
              Padding(
                padding: EdgeInsets.all(32),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      await _confirmAppointment(appointmentData);
                      Get.offAll(HomeScreen());
                    },
                    child: const Text("Confirm Appointment"),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);


  Future<void> _confirmAppointment(Map<String, dynamic> appointmentData) async {
    final controller = Get.put(AppointmentController());

    try {
      if (appointmentData["appointmentDate"] == null ||
          appointmentData["appointmentTime"] == null) {
        Get.snackbar("Error", "Missing required fields.",
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      DateTime appointmentDate = appointmentData["appointmentDate"];
      TimeOfDay appointmentTime = appointmentData["appointmentTime"];

      DateTime appointmentDateTime = DateTime(
        appointmentDate.year,
        appointmentDate.month,
        appointmentDate.day,
        appointmentTime.hour,
        appointmentTime.minute,
      );

      FirebaseFirestore firestore = FirebaseFirestore.instance;
      FirebaseAuth auth = FirebaseAuth.instance;
      User? user = auth.currentUser;
      String? userId = user?.uid;

      String? finalPatientId;
      if (controller.isForSelf.value) {
        finalPatientId = userId;
      } else {
        finalPatientId = controller.patientId ?? appointmentData["selectedPatientId"];
      }

      if (finalPatientId == null) {
        Get.snackbar("Error", "No patient selected.",
            backgroundColor: Colors.red, colorText: Colors.white);
        return;
      }

      Map<String, dynamic> appointment = {
        "appointmentDate": Timestamp.fromDate(appointmentData["appointmentDate"]),
        "Time": "${appointmentTime.hour}:${appointmentTime.minute}",
        "patientName": appointmentData["patientName"] ?? "Unknown",
        "patientAge": appointmentData["patientAge"] ?? "Unknown",
        "patientGender": appointmentData["patientGender"] ?? "Unknown",
        "DoctorId": "doctor123",
        "PatientId": finalPatientId,
        "Status": "scheduled",
        "bookedBy": userId,
        "illness": null,
        "medicines": [],
        "totalCost": 50,
      };

      await firestore.collection("Appointments").add(appointment);

      // Schedule notifications
      // DateTime reminder10 = appointmentDateTime.subtract(Duration(minutes: 10));
      // DateTime reminder15 = appointmentDateTime.subtract(Duration(minutes: 15));
      // DateTime reminder30 = appointmentDateTime.subtract(Duration(minutes: 30));
      //
      // await NotificationService.scheduleNotification(appointment.hashCode + 1, "Upcoming Appointment", "Your appointment is in 10 minutes.", reminder10);
      // await NotificationService.scheduleNotification(appointment.hashCode + 2, "Upcoming Appointment", "Your appointment is in 15 minutes.", reminder15);
      // await NotificationService.scheduleNotification(appointment.hashCode + 3, "Upcoming Appointment", "Your appointment is in 30 minutes.", reminder30);

      Get.snackbar("Success", "Appointment Confirmed!",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Error", "Failed to confirm appointment: $e",
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }


  /// Function to format TimeOfDay into readable string
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('h:mm a').format(dateTime);
  }
}