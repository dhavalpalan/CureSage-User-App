import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/common/widgets/appbar/appbar.dart';
import 'package:curesage/features/main/screens/home/widgets/apt_notification_details.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../utils/helpers/helper_functions.dart';

class AptNotifications extends StatefulWidget {
  const AptNotifications({super.key});

  @override
  _AptNotificationsState createState() => _AptNotificationsState();
}

class _AptNotificationsState extends State<AptNotifications> {
  List<QueryDocumentSnapshot> notifications = [];
  bool isLoading = true; // Track loading state

  @override
  void initState() {
    super.initState();
    _fetchAppointments(); // Call the function here
  }

  Future<void> _fetchAppointments() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      final snapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('bookedBy', isEqualTo: user?.uid)
          .orderBy('appointmentDate', descending: true)
          .orderBy('Time', descending: true)
          .get();

      setState(() {
        notifications = snapshot.docs;
        isLoading = false; // Mark loading as complete
      });
    } catch (e) {
      print("Error fetching appointments: $e");
      setState(() {
        isLoading = false; // Stop loading on error
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);

    return Scaffold(
      appBar: CAppBar(
        title: Text("View Appointments"),
        showBackArrow: true,
      ),
      body: Padding(
        padding: const EdgeInsets.only(top: 16),
        child: isLoading
            ? Center(child: CircularProgressIndicator()) // Show loader while fetching data
            : notifications.isEmpty
            ? Center(
          child: Text(
            "No Appointments available!!",
            style: TextStyle(color: Colors.red, fontSize: 20),
          ),
        )
            : ListView.builder(
          itemCount: notifications.length,
          itemBuilder: (context, index) {
            final notification = notifications[index];
            final data = notification.data() as Map<String, dynamic>;
            final appointmentId = notification.id;
            final appointmentDate = _parseAppointmentDate(data['appointmentDate']);
            final appointmentTime = data['Time'];
            final formattedTime = appointmentTime != null
                ? _formatTimeString(appointmentTime)
                : 'Not Available';

            return GestureDetector(
              onTap: () => _fetchAppointmentDetails(context, appointmentId),
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Container(
                  padding: EdgeInsets.all(16.0),
                  decoration: BoxDecoration(
                    color: Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: darkMode ? Color(0xFF4f4f4f) : Colors.grey,
                    ),
                  ),
                  child: Text(
                    "Appointment on: \n${appointmentDate.day}/${appointmentDate.month}/${appointmentDate.year}\n $formattedTime",
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> _fetchAppointmentDetails(BuildContext context, String appointmentId) async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .doc(appointmentId)
          .get();
      if (snapshot.exists) {
        final appointmentData = snapshot.data();
        Get.to(() => AptNotifDetails(appointmentData: {
          ...appointmentData!,
          'documentId': appointmentId,
        }));
      } else {
        Get.snackbar("Error", "No matching appointment found.");
      }
    } catch (e) {
      print("Error fetching appointment details: $e");
    }
  }

  DateTime _parseAppointmentDate(dynamic date) {
    if (date is Timestamp) {
      return date.toDate();
    } else if (date is String) {
      return _parseDateString(date);
    } else {
      throw FormatException('Invalid date format: $date');
    }
  }

  DateTime _parseDateString(String dateStr) {
    final parts = dateStr.split('/');
    final day = int.parse(parts[0]);
    final month = int.parse(parts[1]);
    final year = int.parse(parts[2]);
    return DateTime(year, month, day);
  }

  String _formatTimeString(dynamic time) {
    if (time is String) {
      try {
        final parsedTime = DateFormat('HH:mm').parse(time);
        return DateFormat('hh:mm a').format(parsedTime);
      } catch (e) {
        print('Error formatting time: $e');
        return 'Invalid time format';
      }
    }
    return 'Time not available';
  }
}