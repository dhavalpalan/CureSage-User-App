import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/features/main/controllers/appointment/appointment_controller.dart';
import 'package:curesage/features/main/screens/home/widgets/reschedule/reschedule_date_time.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../common/widgets/appbar/appbar.dart';
import '../../home/widgets/section_heading.dart';
import '../../medical_history/widgets/history_menu.dart';

class AptNotifDetails extends StatelessWidget {
  final Map<String, dynamic> appointmentData;

  const AptNotifDetails({Key? key, required this.appointmentData}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final patientId = appointmentData['PatientId'] ?? 'N/A';
    final patientName = appointmentData['patientName'] ?? 'Unknown';
    final patientAge = appointmentData['patientAge']?.toString() ?? 'N/A';
    final patientGender = appointmentData['patientGender'] ?? 'N/A';
    final appointmentId = appointmentData['documentId'] ?? "Not Available";
    final appointmentTime = appointmentData['Time'] ?? "Not Available";
    final controller = Get.put(AppointmentController());

    final dynamic dateData = appointmentData['appointmentDate'] ?? appointmentData['date'];
    print("Raw Date Data: $dateData"); // Debugging Output
    String appointmentDate = "No Date Available";
    DateTime? fullAppointmentDateTime;

    if (dateData is Timestamp) {
      fullAppointmentDateTime = dateData.toDate();
      appointmentDate = DateFormat('dd/MM/yyyy').format(fullAppointmentDateTime);
    } else if (dateData is String) {
      try {
        DateTime parsedDate = DateFormat('dd/MM/yyyy').parse(dateData);
        appointmentDate = DateFormat('dd/MM/yyyy').format(parsedDate);
        fullAppointmentDateTime = parsedDate;
      } catch (e) {
        print("Error parsing date: $e");
      }
    }

    if (appointmentTime != "Not Available" && fullAppointmentDateTime != null) {
      try {
        DateTime parsedTime = DateFormat('HH:mm').parse(appointmentTime);
        fullAppointmentDateTime = DateTime(
          fullAppointmentDateTime.year,
          fullAppointmentDateTime.month,
          fullAppointmentDateTime.day,
          parsedTime.hour,
          parsedTime.minute,
        );
      } catch (e) {
        print("Error parsing time: $e");
      }
    }

    bool isPastAppointment = fullAppointmentDateTime != null && fullAppointmentDateTime.isBefore(DateTime.now());

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            CAppBar(
              title: Text("Record details"),
              showBackArrow: true,
            ),
            Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  const SizedBox(height: 8),
                  const SectionHeading(title: 'Patient Details', showActionButton: false),
                  const SizedBox(height: 16),

                  HistoryMenu(title: 'Patient Name', value: patientName, onPressed: () {}),
                  HistoryMenu(title: 'Gender', value: patientGender, onPressed: () {}),
                  HistoryMenu(title: 'Age', value: patientAge, onPressed: () {}),


                  const SizedBox(height: 16),
                  const SectionHeading(title: 'Visit details', showActionButton: false),
                  const SizedBox(height: 16),

                  HistoryMenu(
                    title: 'Visit Date',
                    value: fullAppointmentDateTime != null
                        ? DateFormat('dd-MM-yyyy').format(fullAppointmentDateTime)
                        : "No Date Available",
                    onPressed: () {},
                  ),

                  HistoryMenu(
                    title: 'Visit Time',
                    value: _formatAppointmentTime(appointmentTime),
                    onPressed: () {},
                  ),


                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),

                  if (!isPastAppointment)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        Column(
                          children: [
                            IconButton(
                              onPressed: () =>
                                  controller.deleteAppointmentWarningPopup(context, appointmentId),
                              icon: Icon(Icons.cancel_outlined),
                            ),
                            Text("Cancel\nAppointment", textAlign: TextAlign.center),
                          ],
                        ),
                        const SizedBox(width: 32),
                        Column(
                          children: [
                            IconButton(
                              onPressed: () {
                                try {
                                  Timestamp? timestamp;
                                  if (dateData is Timestamp) {
                                    timestamp = dateData;
                                  } else if (dateData is String) {
                                    DateTime? parsedDate = DateTime.tryParse(dateData);
                                    if (parsedDate != null) {
                                      timestamp = Timestamp.fromDate(parsedDate);
                                    }
                                  }

                                  String? timeString = appointmentData['Time']; // Expecting format like "10:00 AM"
                                  DateTime initialDate = timestamp?.toDate() ?? DateTime.now();
                                  String initialTime = timeString ?? "09:00 AM"; // Default time

                                  print("Navigating to RescheduleDateTime with:");
                                  print("Appointment ID: $appointmentId");
                                  print("Initial Date: $initialDate");
                                  print("Initial Time: $initialTime");

                                  Get.to(() => RescheduleDateTime(appointmentId: appointmentId));
                                } catch (e) {
                                  print("Error parsing appointment date/time: $e");
                                  Get.snackbar("Error", "Invalid appointment date or time.");
                                }
                              },
                              icon: Icon(Icons.schedule_outlined),
                            ),
                            Text("Reschedule\nAppointment", textAlign: TextAlign.center),
                          ],
                        ),
                      ],
                    ),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatAppointmentTime(String time) {
    try {
      // Attempt to parse using 24-hour format
      DateTime parsedTime = DateFormat('HH:mm').parse(time);
      return DateFormat('hh:mm a').format(parsedTime); // Convert to 12-hour format
    } catch (e) {
      print("Error parsing time: $e");
      return "Invalid Time";
    }
  }


}