import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../../../common/widgets/appbar/appbar.dart';

class MedicationsScreen extends StatelessWidget {
  const MedicationsScreen({super.key});

  Stream<List<Map<String, dynamic>>> fetchMedications() async* {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      print("User not logged in.");
      yield [];
      return;
    }

    print("✅ Logged-in User ID: ${user.uid}");

    await for (var snapshot in firestore
        .collection('Appointments')
        .where('bookedBy', isEqualTo: user.uid) // ✅ Only fetch user's appointments
        .where('Status', isEqualTo: 'Completed')
        .snapshots()) {
      var medicationsList = snapshot.docs
          .where((doc) => doc.data().containsKey('medicines') && (doc['medicines'] as List).isNotEmpty)
          .map((doc) {
        var data = doc.data();
        data['id'] = doc.id;

        // Debugging print
        print("📌 Appointment Data: $data");

        return data;
      }).toList();

      yield medicationsList;
    }
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var textTheme = theme.textTheme;
    var cardColor = theme.cardColor;
    var scaffoldBackgroundColor = theme.scaffoldBackgroundColor;
    var primaryTextColor = textTheme.bodyMedium?.color ?? Colors.white;

    return Scaffold(
      appBar: CAppBar(title: Text("Medications"), showBackArrow: true),
      backgroundColor: scaffoldBackgroundColor,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchMedications(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No medications found",
                style: textTheme.bodyLarge?.copyWith(color: primaryTextColor),
              ),
            );
          }

          var appointments = snapshot.data!;
          return ListView.builder(
            itemCount: appointments.length,
            itemBuilder: (context, index) {
              var appointment = appointments[index];
              List<dynamic> medicines = appointment['medicines'] ?? [];

              return Card(
                color: cardColor,
                margin: EdgeInsets.all(10),
                child: ExpansionTile(
                  title: Text(
                    appointment['patientName'] ?? 'Unknown Patient',
                    style: textTheme.titleMedium?.copyWith(color: primaryTextColor),
                  ),
                  subtitle: Text(
                    "Illness: ${appointment['illness'] ?? 'N/A'}",
                    style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                  ),
                  children: medicines.isEmpty
                      ? [
                    Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text(
                        "No medicines prescribed",
                        style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                      ),
                    ),
                  ]
                      : medicines.map((medicine) {
                    String medicineName = medicine['name'] ?? 'Unknown Medicine';
                    int quantity = medicine['quantity'] ?? 0;
                    String eatingTime = medicine['eatingTime'] ?? 'N/A';
                    List<dynamic> timings = medicine['timings'] ?? [];

                    return Padding(
                      padding: EdgeInsets.symmetric(vertical: 5, horizontal: 15),
                      child: RichText(
                        text: TextSpan(
                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                          children: [
                            TextSpan(
                              text: "• $medicineName",
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: primaryTextColor,
                              ),
                            ),
                            TextSpan(
                              text: " - $quantity tablets",
                              style: textTheme.bodyMedium,
                            ),
                            TextSpan(
                              text: " ($eatingTime)",
                              style: textTheme.bodyMedium?.copyWith(
                                fontStyle: FontStyle.italic,
                                color: primaryTextColor,
                              ),
                            ),
                            TextSpan(
                              text: timings.isNotEmpty
                                  ? "\n  Timings: ${timings.join(', ')}"
                                  : "",
                              style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
    );
  }
}