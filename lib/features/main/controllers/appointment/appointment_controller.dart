import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/data/repositories/user/patient/patient_repository.dart';
import 'package:curesage/data/repositories/user/user_repository.dart';
import 'package:curesage/features/main/screens/home/appointment_notification.dart';
import 'package:curesage/features/main/screens/home/home.dart';
import 'package:curesage/utils/loaders/loaders.dart';
import 'package:get/get.dart';
import 'package:flutter/material.dart';
import '../../../../data/repositories/authentication/authentication_repository.dart';
import '../../../personalization/screens/settings/widgets/location_controller.dart';
import '../../screens/notifications/notification_service.dart';

class AppointmentController extends GetxController {
  static AppointmentController get instance => Get.find();
  var bookedSlots = <String>[].obs;
  final isForSelf = true.obs;
  final fname = TextEditingController();
  final lname = TextEditingController();
  final phoneNumber = TextEditingController();
  final age = TextEditingController();
  final address = TextEditingController();
  final gender = RxnString();
  final jsonOutput = TextEditingController(); // To display JSON
  String? patientId;
  final Rxn<DateTime> selectedDate = Rxn<DateTime>();
  final Rxn<TimeOfDay> selectedTime = Rxn<TimeOfDay>();
  final authRepo = AuthenticationRepository.instance;
  final GeolocationController geoController = Get.find();

  GlobalKey<FormState> appointmentFormKey = GlobalKey<FormState>();

  @override
  void onInit() {
    super.onInit();
    Get.lazyPut(() => PatientRepository());
    fetchUserData();
  }

  /// Fetch User Data from Firestore
  void fetchUserData() async {
    try {
      final userRepository = Get.put(UserRepository());
      final user = await userRepository.fetchUserDetails();

      fname.text = user.firstname;
      lname.text = user.lastname;
      phoneNumber.text = user.phoneNumber;
      age.text = user.age;
      gender.value = user.gender;

      if (geoController.isGeolocationEnabled.value) {
        // Wait for geolocation to fetch the address before updating
        await Future.delayed(Duration(milliseconds: 500));
        address.text = geoController.userAddress.value;
      } else {
        address.text = user.address!;
      }


      updateJsonOutput(); // Update JSON display
    } catch (e) {
      print("Error fetching user data: $e");
    }
  }

  /// Updates JSON Output when user selects "For Myself"
  void updateJsonOutput() {
    if (isForSelf.value) {
      final userJson = jsonEncode({
        "First Name": fname.text,
        "Last Name": lname.text,
        "Phone Number": phoneNumber.text,
        "Age": age.text,
        "Gender": gender.value ?? "Not Specified",
      });

      jsonOutput.text = userJson; // Display JSON
    } else {
      jsonOutput.clear(); // Clear JSON if "For Someone Else" is selected
    }
  }

  void clearFormFields() {
    fname.clear();
    lname.clear();
    phoneNumber.clear();
    age.clear();
    gender.value = null;
    updateJsonOutput();
  }

  Future<void> savePatientData() async {
    if (!appointmentFormKey.currentState!.validate()) return;

    try {
      DocumentReference docRef =
      await FirebaseFirestore.instance.collection('Appointments').add({
        "firstName": fname.text,
        "lastName": lname.text,
        "phone": phoneNumber.text,
        "age": age.text,
        "gender": gender.value,
        "appointmentDate": selectedDate.value,
        "Time": selectedTime.value!.format(Get.context!),
        "Status": "booked",
      });

      patientId = docRef.id; // Store the newly generated patient ID

      // Convert selected date and time into DateTime object
      DateTime appointmentDateTime = DateTime(
        selectedDate.value!.year,
        selectedDate.value!.month,
        selectedDate.value!.day,
        selectedTime.value!.hour,
        selectedTime.value!.minute,
      );

      Get.snackbar("Success", "Appointment booked successfully!");

    } catch (e) {
      Get.snackbar("Error", "Failed to save patient data: $e");
    }
  }

  void deleteAppointmentWarningPopup(BuildContext context, String appointmentId) {
    Get.defaultDialog(
      title: "Cancel Appointment",
      middleText: "Are you sure you want to cancel this appointment?",
      confirm: ElevatedButton(
        onPressed: () => deleteAppointment(appointmentId),
        style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text("Cancel Appointment"),
        ),
      ),
      cancel: TextButton(
        onPressed: () => Navigator.of(Get.overlayContext!).pop(),
        child: const Text("No"),
      ),
    );
  }

  // Delete appointment from Firestore
  Future<void> deleteAppointment(String appointmentId) async {
    try {
      // Firestore instance
      FirebaseFirestore firestore = FirebaseFirestore.instance;

      // Debug print
      print("Deleting Appointment ID: $appointmentId");

      // Reference to the appointment document
      DocumentReference appointmentRef =
      firestore.collection('Appointments').doc(appointmentId);

      // Fetch the appointment to check if it exists
      DocumentSnapshot appointmentSnapshot = await appointmentRef.get();

      if (!appointmentSnapshot.exists) {
        print("Appointment not found!");
        return;
      }

      // Delete the appointment
      await appointmentRef.delete();
      print("Appointment deleted successfully.");

      // Delete related notifications from AptNotifications collection
      QuerySnapshot notificationSnapshot = await firestore
          .collection('AptNotifications')
          .where('appointmentId', isEqualTo: appointmentId)
          .get();

      for (var doc in notificationSnapshot.docs) {
        await firestore.collection('AptNotifications').doc(doc.id).delete();
        print("Deleted Notification ID: ${doc.id}");
      }

      print("All related notifications deleted.");

      Get.offAll(AptNotifications());

    } catch (e) {
      print("Error deleting appointment: $e");
    }
  }

  void setAppointmentDateTime(DateTime date, TimeOfDay time) {
    selectedDate.value = date;
    selectedTime.value = time;
  }

  Future<void> rescheduleAppointment(String appointmentId, DateTime newDate, String newTime) async {
    try {
      Timestamp newDateTimestamp = Timestamp.fromDate(newDate);
      final FirebaseFirestore _firestore = FirebaseFirestore.instance;

      // Check if appointment exists
      DocumentSnapshot appointmentDoc = await _firestore.collection('Appointments').doc(appointmentId).get();
      if (!appointmentDoc.exists) {
        Get.snackbar("Error", "Appointment not found. Please try again.");
        return;
      }

      // Update Appointments collection
      await _firestore.collection('Appointments').doc(appointmentId).update({
        'appointmentDate': newDate,
        'Time': newTime,
        'Status': 'Rescheduled',
      });
      print("Appointments collection updated successfully.");

      // Update AptNotifications collection
      QuerySnapshot querySnapshot = await _firestore
          .collection('AptNotifications')
          .where('appointmentId', isEqualTo: appointmentId)
          .get();

      if (querySnapshot.docs.isEmpty) {
        print("⚠No matching documents found in AptNotifications for appointmentId: $appointmentId");
      }

      for (var doc in querySnapshot.docs) {
        print("Updating AptNotifications Document ID: ${doc.id}");
        await _firestore.collection('AptNotifications').doc(doc.id).update({
          'date': newDateTimestamp,
          'appointmentTime': newTime,
        });
      }

      print("AptNotifications collection updated successfully.");
      Get.snackbar("Success", "Appointment Rescheduled Successfully");

    } catch (e) {
      Get.snackbar("Error", "Failed to reschedule appointment: $e");
    }
  }


  Future<List<String>> fetchBookedTimeSlots(DateTime selectedDate) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection("Appointments")
          .where("Date", isEqualTo: Timestamp.fromDate(selectedDate))
          .where("Status", isEqualTo: "booked")
          .get();

      return snapshot.docs.map((doc) => doc["Time"].toString()).toList();
    } catch (e) {
      print("Error fetching booked time slots: $e");
      return [];
    }
  }
}