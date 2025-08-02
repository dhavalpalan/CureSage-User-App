import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';

class AptNotificationController extends GetxController {
  var notificationCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    fetchNotifications();
  }

  Future<void> fetchNotifications() async {
    try {
      User? user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final now = DateTime.now();
      final todayStart = DateTime(now.year, now.month, now.day);

      final snapshot = await FirebaseFirestore.instance
          .collection('Appointments')
          .where('bookedBy', isEqualTo: user.uid)
          .where('Status', isEqualTo: 'scheduled') // Only scheduled appointments
          .where('appointmentDate', isGreaterThanOrEqualTo: Timestamp.fromDate(todayStart)) // Future or today
          .get();

      int count = 0;

      for (var doc in snapshot.docs) {
        var appointmentDate = (doc['appointmentDate'] as Timestamp).toDate();
        var appointmentTime = doc['Time'].toString(); // Stored as "HH:mm" or "hh:mm a"

        if (_isValidAppointment(appointmentDate, appointmentTime, now)) {
          count++;
        }
      }

      notificationCount.value = count; // Update observable count
    } catch (e) {
      print("Error fetching notifications: $e");
    }
  }

  /// **Check if the appointment is valid (not past the current time)**
  bool _isValidAppointment(DateTime appointmentDate, String appointmentTime, DateTime now) {
    try {
      // If it's a future date, it's valid
      if (appointmentDate.isAfter(now)) return true;

      // If it's today, check if the time is still in the future
      if (_isSameDay(appointmentDate, now)) {
        DateTime appointmentDateTime = _parseTime(appointmentDate, appointmentTime);
        return appointmentDateTime.isAfter(now);
      }

      return false;
    } catch (e) {
      print("Error checking appointment validity: $e");
      return false;
    }
  }

  /// **Convert Firestore stored time ("HH:mm" or "hh:mm a") to DateTime**
  DateTime _parseTime(DateTime date, String time) {
    try {
      List<String> timeParts = time.split(':');
      int hour = int.parse(timeParts[0]);
      int minute = int.parse(timeParts[1].split(' ')[0]); // Handle "hh:mm AM/PM" format

      if (time.toLowerCase().contains('pm') && hour != 12) hour += 12; // Convert PM
      if (time.toLowerCase().contains('am') && hour == 12) hour = 0;   // Convert 12 AM to 0

      return DateTime(date.year, date.month, date.day, hour, minute);
    } catch (e) {
      print("Error parsing time: $e");
      return date;
    }
  }

  /// **Check if two DateTimes are the same day**
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year && date1.month == date2.month && date1.day == date2.day;
  }


}
