import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';


class AppointmentModel {
  final String id;
  final String patientId;
  final DateTime date;
  final String time;
  final String doctorId;
  final String status; // e.g., Available, Scheduled, Completed,
  final String bookedBy;
  final String? illness;
  final List<String> medicines;

  AppointmentModel({
    required this.id,
    required this.patientId,
    required this.date,
    required this.time,
    required this.doctorId,
    this.status = 'available',
    this.illness,
    List<String>? medicines,
    String? bookedBy
  }): medicines = medicines ?? [], bookedBy = bookedBy ?? FirebaseAuth.instance.currentUser?.uid ?? '';

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'PatientId': patientId,
      'Date': Timestamp.fromDate(date),
      'Time': time,
      'DoctorId': doctorId,
      'Status': status,
      'bookedBy': bookedBy,
      'illness': illness,
      'medicines': medicines,
    };
  }

  factory AppointmentModel.fromSnapshot(DocumentSnapshot<Map<String, dynamic>> document) {
    final data = document.data();
    if (data != null) {
      print("🛠 Parsing Document: ${document.id}");

      // Debug: Print all field types
      data.forEach((key, value) {
        print("🔹 $key: $value (Type: ${value.runtimeType})");
      });

      return AppointmentModel(
        id: data['id'] ?? '', // Make sure this is present
        patientId: data['PatientId'] ?? '',
        date: data['appointmentDate'] is Timestamp
            ? (data['appointmentDate'] as Timestamp).toDate()
            : DateTime.now(),
        time: data['Time'] ?? '',
        doctorId: data['DoctorId'] ?? '',
        status: data['Status'] ?? 'Scheduled',
        bookedBy: data['bookedBy'] ?? '',
        illness: data['illness'] ?? 'Unknown', // ✅ Ensuring non-null string
        medicines: (data['medicines'] as List<dynamic>?)?.map((e) => e.toString()).toList() ?? [],
      );
    } else {
      throw Exception('Appointment document data is null');
    }
  }

}