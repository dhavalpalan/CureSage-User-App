import 'package:curesage/features/main/screens/home/appointment_notification.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../../../../../../common/widgets/appbar/appbar.dart';
import '../../../../controllers/appointment/appointment_controller.dart';

class RescheduleDetails extends StatelessWidget {
  final String appointmentId;
  final DateTime newDate;
  final String newTime;
  final AppointmentController controller = Get.put(AppointmentController());

  RescheduleDetails({
    Key? key,
    required this.appointmentId,
    required this.newDate,
    required this.newTime,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CAppBar(title: Text("Confirm Reschedule"),showBackArrow: true),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              "New Appointment Details",
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),
            Text("Date: ${DateFormat('yyyy-MM-dd').format(newDate)}",
                style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 16),
            Text("Time: $newTime", style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: 32),

            /// Confirm Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  controller.rescheduleAppointment(appointmentId, newDate, newTime);
                  Get.offAll(AptNotifications());
                },
                child: Text("Confirm Appointment"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
