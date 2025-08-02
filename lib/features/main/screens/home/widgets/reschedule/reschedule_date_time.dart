import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curesage/features/main/screens/home/widgets/reschedule/reschedule_details.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../common/widgets/appbar/appbar.dart';
import '../../../appointment/appointment_date_time.dart';

class RescheduleDateTime extends StatelessWidget {
  RescheduleDateTime({super.key, required this.appointmentId});

  final String appointmentId;
  final ValueNotifier<DateTime?> _selectedDate = ValueNotifier<DateTime?>(null);
  final ValueNotifier<TimeOfDay?> _selectedTime = ValueNotifier<TimeOfDay?>(null);
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text('Reschedule Appointment'), showBackArrow: true),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  /// Fetch Available Dates Dynamically (Future Dates Only)
                  Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: SizedBox(
                      height: 80,
                      child: StreamBuilder<QuerySnapshot>(
                        stream: firestore.collection('AvailableAppointments').snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) return Center(child: CircularProgressIndicator());

                          DateTime now = DateTime.now();
                          List<DateTime> availableDates = snapshot.data!.docs
                              .map((doc) => (doc['date'] as Timestamp).toDate())
                              .where((date) => date.isAfter(now) || DateFormat('yyyy-MM-dd').format(date) == DateFormat('yyyy-MM-dd').format(now))
                              .toSet()
                              .toList();

                          return ValueListenableBuilder<DateTime?>(
                            valueListenable: _selectedDate,
                            builder: (context, selectedDate, child) {
                              return ListView(
                                scrollDirection: Axis.horizontal,
                                children: availableDates.map((date) {
                                  return DateCard(
                                    date: date,
                                    isSelected: selectedDate != null &&
                                        DateFormat('yyyy-MM-dd').format(selectedDate) ==
                                            DateFormat('yyyy-MM-dd').format(date),
                                    onTap: () {
                                      _selectedDate.value = date;
                                      _selectedTime.value = null;
                                    },
                                  );
                                }).toList(),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  /// Fetch Available Time Slots for Selected Date
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Text(
                      'Available Slots',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),

                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32.0, horizontal: 16.0),
                    child: ValueListenableBuilder<DateTime?>(
                      valueListenable: _selectedDate,
                      builder: (context, selectedDate, child) {
                        if (selectedDate == null) {
                          return Center(child: Text("Select a date first"));
                        }

                        return StreamBuilder<QuerySnapshot>(
                          stream: firestore.collection('Appointments').where('appointmentDate', isEqualTo: Timestamp.fromDate(selectedDate)).snapshots(),
                          builder: (context, appointmentSnapshot) {
                            if (!appointmentSnapshot.hasData) return Center(child: CircularProgressIndicator());

                            String? currentBookedSlot;
                            for (var doc in appointmentSnapshot.data!.docs) {
                              if (doc.id == appointmentId) {
                                currentBookedSlot = doc['Time'];  // Get current booked time
                              }
                            }

                            return StreamBuilder<QuerySnapshot>(
                              stream: firestore.collection('AvailableAppointments').where('date', isEqualTo: Timestamp.fromDate(selectedDate)).snapshots(),
                              builder: (context, snapshot) {
                                if (!snapshot.hasData) {
                                  return Center(child: CircularProgressIndicator());
                                }

                                List<TimeOfDay> availableSlots = snapshot.data!.docs
                                    .map((doc) => _convertTimestampToTimeOfDay(doc['time']))
                                    .toList();

                                availableSlots.sort((a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute));

                                // Convert current booked slot to formatted string for comparison
                                String formattedCurrentBookedSlot = currentBookedSlot != null ? _formatTime(_parseTime(currentBookedSlot)) : '';

                                return ValueListenableBuilder<TimeOfDay?>(
                                    valueListenable: _selectedTime,
                                    builder: (context, selectedTime, _) {
                                      return TimeSlotSelector(
                                        availableSlots: availableSlots,
                                        selectedTime: _selectedTime.value,
                                        onTimeSelected: (time) {
                                          _selectedTime.value = time;
                                        },
                                        disabledSlots: formattedCurrentBookedSlot.isNotEmpty ? [formattedCurrentBookedSlot] : [],
                                      );
                                    }
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          /// Submit Button
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: ValueListenableBuilder<DateTime?>(
              valueListenable: _selectedDate,
              builder: (context, selectedDate, child) {
                return ValueListenableBuilder<TimeOfDay?>(
                  valueListenable: _selectedTime,
                  builder: (context, selectedTime, child) {
                    final bool isEnabled = selectedDate != null && selectedTime != null;

                    return SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isEnabled
                            ? () {
                          Get.to(() => RescheduleDetails(
                            appointmentId: appointmentId,
                            newDate: selectedDate,
                            newTime: _formatTime(selectedTime!),
                          ));
                        }
                            : null,
                        child: const Text('Next'),
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  /// Convert Firestore Timestamp to TimeOfDay
  TimeOfDay _convertTimestampToTimeOfDay(dynamic time) {
    try {
      if (time is Timestamp) {
        DateTime dateTime = time.toDate();
        return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
      } else if (time is String) {
        List<String> parts = time.split(':');
        if (parts.length == 2) {
          return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        }
      }
    } catch (e) {
      print("Error converting time: $time, Exception: $e");
    }
    throw FormatException('Invalid time format: $time');
  }



  /// Convert a formatted time string (e.g., "10:30 AM") back to TimeOfDay
  TimeOfDay _parseTime(String formattedTime) {
    try {
      if (formattedTime.contains(":") && !formattedTime.contains("AM") && !formattedTime.contains("PM")) {
        List<String> parts = formattedTime.split(':');
        if (parts.length == 2) {
          return TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        }
      }
      final DateTime dateTime = DateFormat("h:mm a").parse(formattedTime);
      return TimeOfDay(hour: dateTime.hour, minute: dateTime.minute);
    } catch (e) {
      print("Error parsing time: $formattedTime, Exception: $e");
      throw FormatException('Invalid formatted time: $formattedTime');
    }
  }


  /// Format TimeOfDay to 12-hour format
  String _formatTime(TimeOfDay time) {
    final now = DateTime.now();
    final dateTime = DateTime(now.year, now.month, now.day, time.hour, time.minute);
    return DateFormat('h:mm a').format(dateTime);
  }
}