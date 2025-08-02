import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/features/main/screens/appointment/appointment_details.dart';
import 'package:curesage/utils/helpers/helper_functions.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../../common/widgets/appbar/appbar.dart';
import '../../controllers/appointment/appointment_controller.dart';

class AptDateTime extends StatefulWidget {
  @override
  _AptDateTimeState createState() => _AptDateTimeState();
}

class _AptDateTimeState extends State<AptDateTime> {
  final controller = Get.put(AppointmentController());
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  List<DateTime> availableDates = [];
  List<TimeOfDay> availableSlots = [];
  List<TimeOfDay> bookedSlots = [];

  @override
  void initState() {
    super.initState();
    _fetchAvailableDates();
  }

  /// Fetch available dates from Firestore and filter past dates
  void _fetchAvailableDates() {
    firestore.collection('AvailableAppointments').snapshots().listen((snapshot) {
      DateTime now = DateTime.now();
      List<DateTime> dates = snapshot.docs
          .map((doc) => (doc['date'] as Timestamp).toDate())
          .where((date) => date.isAfter(DateTime(now.year, now.month, now.day - 1))) // Keep today & future
          .toSet()
          .toList()
        ..sort((a, b) => a.compareTo(b));

      setState(() {
        availableDates = dates;
      });
    });
  }

  /// Fetch available time slots for the selected date & remove booked slots
  void _fetchAvailableTimeSlots() {
    if (selectedDate == null) return;

    firestore
        .collection('AvailableAppointments')
        .where('date', isEqualTo: Timestamp.fromDate(selectedDate!))
        .snapshots()
        .listen((snapshot) {
      DateTime now = DateTime.now();
      TimeOfDay nowTime = TimeOfDay(hour: now.hour, minute: now.minute);

      // Fetch all available slots for the selected date
      List<TimeOfDay> slots = snapshot.docs
          .map((doc) => _convertTimestampToTimeOfDay(doc['time']))
          .where((time) {
        // Remove past times if today is selected
        if (DateFormat('yyyy-MM-dd').format(selectedDate!) == DateFormat('yyyy-MM-dd').format(now)) {
          return time.hour > nowTime.hour || (time.hour == nowTime.hour && time.minute > nowTime.minute);
        }
        return true;
      })
          .toList()
        ..sort((a, b) => a.hour == b.hour ? a.minute.compareTo(b.minute) : a.hour.compareTo(b.hour));

      // Now fetch booked slots and remove only those from available slots
      _fetchBookedTimeSlots(slots);
    });
  }

  void _fetchBookedTimeSlots(List<TimeOfDay> available) {
    firestore
        .collection('Appointments')
        .where('appointmentDate', isEqualTo: Timestamp.fromDate(selectedDate!)) // Match only the date
        .snapshots()
        .listen((snapshot) {
      List<String> bookedTimes = snapshot.docs.map((doc) => doc['Time'] as String).toList();

      setState(() {
        bookedSlots = bookedTimes.map((t) => _parseTimeString(t)).toList();
        availableSlots = available.where((slot) => !bookedSlots.contains(slot)).toList();
      });

      debugPrint("Booked Slots: $bookedSlots");
      debugPrint("Available Slots after filtering: $availableSlots");
    });
  }

  /// Convert "12:00" string to TimeOfDay
  TimeOfDay _parseTimeString(String time) {
    final parts = time.split(':');
    return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
  }




  /// Convert Firestore Timestamp to TimeOfDay
  TimeOfDay _convertTimestampToTimeOfDay(Timestamp timestamp) {
    DateTime dateTime = timestamp.toDate();
    return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(

      appBar: CAppBar(title: Text('Select Date & Time'), showBackArrow: true),
      body: SingleChildScrollView(
        child: Column(
          children: [
            /// Date Selection
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                height: 80,
                child: availableDates.isEmpty
                    ? Center(child: CircularProgressIndicator())
                    : ListView(
                  scrollDirection: Axis.horizontal,
                  children: availableDates.map((date) {
                    final isSelected = selectedDate != null &&
                        DateFormat('yyyy-MM-dd').format(selectedDate!) ==
                            DateFormat('yyyy-MM-dd').format(date);
        
                    return DateCard(
                      date: date,
                      isSelected: isSelected,
                      onTap: () {
                        setState(() {
                          selectedDate = date;
                          selectedTime = null;
                          _fetchAvailableTimeSlots();
                        });
                      },
                    );
                  }).toList(),
                ),
              ),
            ),
        
            /// Time Slot Selection
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Text('Available Slots', style: Theme.of(context).textTheme.bodyMedium),
            ),
        
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
              child: selectedDate == null
                  ? Center(child: Text("Select a date first"))
                  : availableSlots.isEmpty
                  ? Center(child: Text("No available slots", style: TextStyle(color: Colors.red, fontSize: 16)))
                  : TimeSlotSelector(
                availableSlots: availableSlots,
                selectedTime: selectedTime,
                onTimeSelected: (time) {
                  setState(() {
                    selectedTime = time;
                  });
                },
              ),
            ),
        
            /// Submit Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: (selectedDate != null && selectedTime != null)
                      ? () {
                    Get.to(() => AptDetails(appointmentData: {
                      "appointmentDate": selectedDate,
                      "appointmentTime": selectedTime,
                      "patientName": "${controller.fname.text} ${controller.lname.text}",
                      "patientAge": controller.age.text,
                      "patientGender": controller.gender.value,
                    }));
                  }
                      : null,
                  style: ButtonStyle(
                    backgroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.disabled)) {
                        return Colors.grey.shade700; // Softer disabled color
                      }
                      return Colors.blue; // Enabled color
                    }),
                    foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.disabled)) {
                        return Colors.white70; // Text color for disabled state
                      }
                      return Colors.white; // Text color for enabled state
                    }),
                    shadowColor: WidgetStateProperty.resolveWith<Color>((states) {
                      if (states.contains(WidgetState.disabled)) {
                        return Colors.transparent; // No shadow when disabled
                      }
                      return Colors.black26; // Subtle shadow when enabled
                    }),
                    elevation: WidgetStateProperty.resolveWith<double>((states) {
                      if (states.contains(WidgetState.disabled)) {
                        return 0; // No elevation when disabled
                      }
                      return 4; // Slight elevation when enabled
                    }),
                    shape: WidgetStateProperty.all(
                      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                  ),
                  child: const Text('Next'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}


/// Date Card Widget
class DateCard extends StatelessWidget {
  final DateTime date;
  final bool isSelected;
  final VoidCallback onTap;

  const DateCard({super.key, required this.date, this.isSelected = false, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 8.0),
        width: 60,
        decoration: BoxDecoration(
          color: isSelected ? Colors.blue : (darkMode ? Colors.black : Colors.white),
          borderRadius: BorderRadius.circular(8.0),
          border: Border.all(color: isSelected ? Colors.blue : Colors.grey),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(DateFormat('E').format(date), style: Theme.of(context).textTheme.bodySmall),
            SizedBox(height: 4),
            Text(DateFormat('d').format(date), style: Theme.of(context).textTheme.headlineSmall),
          ],
        ),
      ),
    );
  }
}

/// Time Slot Selector
class TimeSlotSelector extends StatelessWidget {
  final List<TimeOfDay> availableSlots;
  final TimeOfDay? selectedTime;
  final ValueChanged<TimeOfDay> onTimeSelected;
  final List<String> disabledSlots; // 🔹 Add this parameter to disable specific slots

  const TimeSlotSelector({
    super.key,
    required this.availableSlots,
    required this.selectedTime,
    required this.onTimeSelected,
    this.disabledSlots = const [], // 🔹 Default empty (for new appointments)
  });

  @override
  Widget build(BuildContext context) {
    final darkMode = CHelperfunctions.isDarkMode(context);

    return availableSlots.isEmpty
        ? Center(child: Text("No available slots for this date", style: TextStyle(color: Colors.red, fontSize: 16)))
        : SingleChildScrollView(
          child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 2.5,
                ),
                itemCount: availableSlots.length,
                itemBuilder: (context, index) {
          final time = availableSlots[index];
          final formattedTime = _formatTime(time);
          final isSelected = time == selectedTime;
          final isDisabled = disabledSlots.contains(formattedTime); // 🔹 Check if this time is disabled
          
          return GestureDetector(
            onTap: isDisabled ? null : () => onTimeSelected(time),
            child: Container(
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isDisabled
                    ? Colors.grey.withOpacity(0.3) // 🔹 Grey out disabled slots
                    : isSelected
                    ? Colors.blue.withOpacity(0.2)
                    : (darkMode ? Colors.black : Colors.white),
                border: Border.all(
                  color: isSelected
                      ? Colors.blue
                      : isDisabled
                      ? Colors.grey // 🔹 Change border for disabled slots
                      : Colors.grey,
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                formattedTime,
                style: TextStyle(
                  color: isDisabled ? Colors.black54 : (darkMode ? Colors.white : Colors.black),
                ),
              ),
            ),
          );
                },
              ),
        );
  }

  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('h:mm a').format(dateTime); // Converts to 12-hour format
  }
}