import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../common/widgets/appbar/appbar.dart';

class Diseases extends StatelessWidget {
  const Diseases({super.key});

  Stream<List<Map<String, dynamic>>> fetchDiseases() async* {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      print("User not logged in.");
      yield [];
      return;
    }

    print("Logged-in User ID: \${user.uid}");

    await for (var snapshot in firestore
        .collection('Appointments')
        .where('bookedBy', isEqualTo: user.uid)
        .where('Status', isEqualTo: 'Completed')
        .snapshots()) {
      var diseasesList = snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;

        // Ensure appointmentDate is properly formatted
        if (data.containsKey('appointmentDate') && data['appointmentDate'] is Timestamp) {
          data['appointmentDate'] = (data['appointmentDate'] as Timestamp).toDate();
        } else {
          data['appointmentDate'] = DateTime(2000, 1, 1); // Default date
        }

        return data;
      }).toList();

      // Sort by most recent appointment
      diseasesList.sort((a, b) => (b['appointmentDate'] as DateTime).compareTo(a['appointmentDate'] as DateTime));

      yield diseasesList;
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
      appBar: CAppBar(title: Text("Diseases History"), showBackArrow: true),
      backgroundColor: scaffoldBackgroundColor,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchDiseases(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No disease history found",
                style: textTheme.bodyLarge?.copyWith(color: primaryTextColor),
              ),
            );
          }

          var diseases = snapshot.data!;
          return ListView.builder(
            itemCount: diseases.length,
            itemBuilder: (context, index) {
              var disease = diseases[index];

              return Card(
                color: cardColor,
                margin: EdgeInsets.all(10),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Illness: ${disease['illness'] ?? 'N/A'}",
                        style: textTheme.titleMedium?.copyWith(
                          color: primaryTextColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Patient Name: ${disease['patientName']?? 'N/A'}",
                        style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Date: ${disease['appointmentDate'] != null ? DateFormat('dd-MM-yyyy').format(disease['appointmentDate']) : 'N/A'}",
                        style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                      ),
                      Text(
                        "Time: ${disease['Time'] ?? 'N/A'}",
                        style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
