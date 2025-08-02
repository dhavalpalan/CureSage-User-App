import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../features/main/models/appointment_model.dart';

class AppointmentRepository extends GetxController {
  static AppointmentRepository get instance => Get.find();

  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  Future<void> saveAppointment(AppointmentModel appointment) async {
    try {
      await _db.collection("Appointments").doc(appointment.id).set(appointment.toJson());
    } catch (e) {
      throw "Failed to save appointment: \$e";
    }
  }

  // Future<List<AppointmentModel>> fetchAppointments(String patientId) async {
  //   try {
  //     final snapshot = await _db.collection("Appointments")
  //         .where("PatientId", isEqualTo: patientId)
  //         .get();
  //
  //     return snapshot.docs.map((doc) => AppointmentModel.fromSnapshot(doc)).toList();
  //   } catch (e) {
  //     throw "Failed to fetch appointments: \$e";
  //   }
  // }

  Future<void> updateAppointmentStatus(String appointmentId, String newStatus) async {
    try {
      await FirebaseFirestore.instance.collection('Appointments').doc(appointmentId).update({
        'Status': newStatus,
      });
      print("Appointment $appointmentId updated to $newStatus.");
    } catch (e) {
      print("Error updating appointment status: $e");
    }
  }

  TimeOfDay _timeFromString(String timeStr) {
    final timeParts = timeStr.split(':');
    final hour = int.parse(timeParts[0]);
    final minute = int.parse(timeParts[1]);
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> addAppointmentNotification(String appointmentId, DateTime appointmentDate,TimeOfDay appointmentTime) async {
    try {
      User? user= FirebaseAuth.instance.currentUser;
      final formattedTime = appointmentTime.format(Get.context!);
      final combinedDateTime = DateTime(
        appointmentDate.year,
        appointmentDate.month,
        appointmentDate.day,
        appointmentTime.hour,
        appointmentTime.minute,
      );
      final bookedby = user?.uid;
      await _db.collection('AptNotifications').add({
        'appointmentId': appointmentId,
        'date':  Timestamp.fromDate(appointmentDate), // Store formatted date as string
        'appointmentTime': formattedTime, // Store the time as a string
        'bookedBy': bookedby,
      });

      print(
          "Notification added for appointment on ${appointmentDate.toLocal()}");
    } catch (e) {
      print("Error adding appointment notification: $e");
    }
  }

  Future<List<AppointmentModel>> getUserAppointments({bool forMyself = true}) async {
    try {
      // Retrieve the currently logged-in user
      User? user = _auth.currentUser;
      print('id for user is: $user ');
      if (user == null) {
        throw Exception("User not logged in");
      }


      QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore.instance
          .collection('Appointments').where('bookedBy', isEqualTo: user.uid)
          .get();

      if (snapshot.docs.isEmpty) {
        print("No Appointments Found.");
        return [];
      }

      // Debugging: Print raw fetched data before conversion
      for (var doc in snapshot.docs) {
        print("🔍 Raw Fetched Appointment (${doc.id}): ${doc.data()}");

        // Check if 'illness' is present and its type
        if (!doc.data().containsKey('illness')) {
          print("❌ 'illness' key is missing in document ${doc.id}");
        } else {
          print("✅ 'illness' value in document ${doc.id}: ${doc.data()['illness']} (Type: ${doc.data()['illness'].runtimeType})");
        }
      }

      List<AppointmentModel> appointments = snapshot.docs.map((doc) {
        try {
          return AppointmentModel.fromSnapshot(doc);
        } catch (e) {
          print("❌ Error parsing document ${doc.id}: $e");
          print("⚠️ Raw Data: ${doc.data()}"); // Print the entire document
          return null; // Handle the error
        }
      }).whereType<AppointmentModel>().toList(); // Remove null values


      return appointments;
    } catch (e) {
      print("Error fetching appointments: $e");
      return [];
    }
  }

}