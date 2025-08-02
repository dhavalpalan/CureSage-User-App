import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../../common/widgets/appbar/appbar.dart';

class RecentVisits extends StatelessWidget {
  const RecentVisits({super.key});

  Stream<List<Map<String, dynamic>>> fetchRecentVisits() async* {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      print("User not logged in.");
      yield [];
      return;
    }

    print("Logged-in User ID: ${user.uid}");

    await for (var snapshot in firestore
        .collection('Appointments')
        .where('bookedBy', isEqualTo: user.uid)
        .snapshots()) {
      var visitsList = snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;

        // Ensure appointmentDate is properly casted
        DateTime appointmentDateTime = DateTime(2000, 1, 1);
        if (data.containsKey('appointmentDate') && data['appointmentDate'] is Timestamp) {
          appointmentDateTime = (data['appointmentDate'] as Timestamp).toDate();
        }

        // Format date as dd-MM-yy
        String formattedDate = "${appointmentDateTime.day.toString().padLeft(2, '0')}-"
            "${appointmentDateTime.month.toString().padLeft(2, '0')}-"
            "${appointmentDateTime.year.toString().substring(2)}";

        // Format time as 12-hour format with AM/PM
        String formattedTime = data.containsKey('Time') ? _formatTime(data['Time']) : "N/A";

        return {
          'patientName': data['patientName'] ?? 'Unknown',
          'formattedDateTime': "$formattedDate at $formattedTime",
        };
      }).toList();

      // Sort by most recent appointment
      visitsList.sort((a, b) => b['formattedDateTime'].compareTo(a['formattedDateTime']));

      yield visitsList;
    }
  }

  String _formatTime(String time) {
    try {
      DateTime parsedTime = DateFormat('HH:mm').parse(time);
      return DateFormat('hh:mm a').format(parsedTime); // Convert to 12-hour format
    } catch (e) {
      print("Error parsing time: $e");
      return "Invalid Time";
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
      appBar: CAppBar(title: Text("Recent Visits"), showBackArrow: true),
      backgroundColor: scaffoldBackgroundColor,
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: fetchRecentVisits(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No recent visits found",
                style: textTheme.bodyLarge?.copyWith(color: primaryTextColor),
              ),
            );
          }

          var visits = snapshot.data!;
          return ListView.builder(
            itemCount: visits.length,
            itemBuilder: (context, index) {
              var visit = visits[index];

              return Card(
                color: cardColor,
                margin: EdgeInsets.all(10),
                child: Padding(
                  padding: EdgeInsets.all(10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        visit['formattedDateTime'],
                        style: textTheme.titleMedium?.copyWith(
                          color: primaryTextColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        "Patient Name: ${visit['patientName']}",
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