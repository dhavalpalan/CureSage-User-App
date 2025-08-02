import 'package:flutter/material.dart';
import '../../../../../common/widgets/appbar/appbar.dart';
import '../../home/widgets/section_heading.dart';
import 'history_menu.dart';

class RecordDetails extends StatelessWidget {
  final String appointmentDate;
  final String appointmentTime;
  final String illness;
  final List<String> medicines;

  const RecordDetails({super.key, required this.appointmentDate, required this.appointmentTime, required this.illness, required this.medicines});

  @override
  Widget build(BuildContext context) {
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
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Visit details', showActionButton: false),
                    const SizedBox(height: 16),

                    HistoryMenu(title: 'Visit Date', value: appointmentDate, onPressed: (){},),
                    HistoryMenu(title: 'Visit Time', value: appointmentTime, onPressed: (){},),
                    HistoryMenu(title: 'Illness', value: illness, onPressed: (){},),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 16),
                    const SectionHeading(title: 'Prescription Information', showActionButton: false),
                    const SizedBox(height: 16),
                    for (String medicine in medicines)
                      HistoryMenu(title: medicine, value: 'Morning/Evening', onPressed: () {}),
                    const SizedBox(height: 16),

                  ],
                )
            ),
          ],
        ),
      ),
    );
  }
}
