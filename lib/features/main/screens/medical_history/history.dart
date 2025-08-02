import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../../../../common/widgets/appbar/appbar.dart';
import '../home/widgets/search_container.dart';

class MHistory extends StatefulWidget {
  final String? searchQuery; // Accept search query from HomeScreen
  const MHistory({super.key, this.searchQuery});

  @override
  _MHistoryState createState() => _MHistoryState();
}

class _MHistoryState extends State<MHistory> {
  final TextEditingController searchController = TextEditingController();
  String? searchQuery;

  @override
  void initState() {
    super.initState();
    searchQuery = widget.searchQuery; // Use searchQuery from HomeScreen if provided
    searchController.text = searchQuery ?? ""; // Pre-fill the search bar if searching from HomeScreen
  }

  Stream<List<Map<String, dynamic>>> fetchMedicalHistory() async* {
    final firestore = FirebaseFirestore.instance;
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      yield [];
      return;
    }

    await for (var snapshot in firestore
        .collection('Appointments')
        .where('bookedBy', isEqualTo: user.uid)
        .where('Status', isEqualTo: 'Completed')
        .snapshots()) {
      var historyList = snapshot.docs.map((doc) {
        var data = doc.data();
        data['id'] = doc.id;

        if (data.containsKey('appointmentDate') && data['appointmentDate'] is Timestamp) {
          data['appointmentDate'] = (data['appointmentDate'] as Timestamp).toDate();
        } else {
          data['appointmentDate'] = DateTime(2000, 1, 1);
        }

        return data;
      }).toList();

      historyList.sort((a, b) => (b['appointmentDate'] as DateTime).compareTo(a['appointmentDate'] as DateTime));

      // Apply search filter by illness if searchQuery is not empty
      if (searchQuery != null && searchQuery!.isNotEmpty) {
        historyList = historyList
            .where((appointment) =>
        appointment['illness'] != null &&
            appointment['illness'].toString().toLowerCase().contains(searchQuery!.toLowerCase()))
            .toList();
      }

      yield historyList;
    }
  }

  void handleSearch() {
    setState(() {
      searchQuery = searchController.text.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    var textTheme = theme.textTheme;
    var cardColor = theme.cardColor;
    var scaffoldBackgroundColor = theme.scaffoldBackgroundColor;
    var primaryTextColor = textTheme.bodyMedium?.color ?? Colors.white;

    return Scaffold(
      appBar: CAppBar(title: Text("Medical History"), showBackArrow: true),
      backgroundColor: scaffoldBackgroundColor,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(10.0),
            child: SearchContainer(
              searchController: searchController,
              onSearch: handleSearch,
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Map<String, dynamic>>>(
              stream: fetchMedicalHistory(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return Center(child: CircularProgressIndicator());
                }
                if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return Center(
                    child: Text(
                      "No medical history found",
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
                    bool hasMedicines = medicines.isNotEmpty;

                    return Card(
                      color: cardColor,
                      margin: EdgeInsets.all(10),
                      child: Padding(
                        padding: EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appointment['patientName'] ?? 'Unknown Patient',
                              style: textTheme.titleMedium?.copyWith(
                                color: primaryTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text(
                              "Illness: ${appointment['illness'] ?? 'N/A'}",
                              style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                            ),
                            Text(
                              "Date: ${appointment['appointmentDate'] != null ? appointment['appointmentDate'].toString().split(' ')[0] : 'N/A'}",
                              style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                            ),
                            SizedBox(height: 10),
                            Text(
                              "Medicines:",
                              style: textTheme.titleSmall?.copyWith(
                                color: primaryTextColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            hasMedicines
                                ? Column(
                              children: medicines.map((medicine) {
                                return Card(
                                  color: cardColor,
                                  margin: EdgeInsets.symmetric(vertical: 5),
                                  child: Padding(
                                    padding: EdgeInsets.all(8),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          "Name: ${medicine['name'] ?? 'Unknown'}",
                                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                        ),
                                        Text(
                                          "Quantity: ${medicine['quantity'] ?? 'N/A'}",
                                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                        ),
                                        Text(
                                          "Eating Time: ${medicine['eatingTime'] ?? 'N/A'}",
                                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                        ),
                                        Text(
                                          "Times: ${medicine['times'] != null && medicine['times'].isNotEmpty ? medicine['times'].join(', ') : 'N/A'}",
                                          style: textTheme.bodyMedium?.copyWith(color: primaryTextColor),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }).toList(),
                            )
                                : Padding(
                              padding: EdgeInsets.symmetric(vertical: 5),
                              child: Text(
                                "No medicines prescribed",
                                style: textTheme.bodyMedium?.copyWith(
                                  color: Colors.redAccent,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            ),
                          ],
                        ),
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
}