import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class MHistoryController extends GetxController {
  var searchQuery = ''.obs;
  var allAppointments = <DocumentSnapshot>[].obs;
  var filteredAppointments = <DocumentSnapshot>[].obs;
  var showReviewBox = false.obs;

  @override
  void onInit() {
    super.onInit();
    fetchAppointments();
  }

  Future<void> fetchAppointments() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        print("User not logged in.");
        return;
      }
      print("✅ User object exists.");
      print("User id is: ${user.uid}"); // Debug print

      final snapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('bookedBy', isEqualTo: user.uid)
          .get();
      print("Appointments booked are: ${snapshot.docs}");
      allAppointments.assignAll(snapshot.docs);
      filterAppointments(); // Apply initial filtering


    } catch (e) {
      print('Error fetching appointments: $e');
    }
  }

  void filterAppointments() {
    if (searchQuery.value.isEmpty) {
      filteredAppointments.assignAll(allAppointments);
    } else {
      filteredAppointments.assignAll(
        allAppointments.where((appointment) {
          String appointmentDate = DateFormat('dd-MM-yyyy')
              .format((appointment['Date'] as Timestamp).toDate());
          return appointmentDate.contains(searchQuery.value);
        }).toList(),
      );
    }
  }
}
