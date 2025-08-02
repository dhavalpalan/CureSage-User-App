import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:pdf/pdf.dart';
import 'package:path_provider/path_provider.dart';
import 'dart:io';
import 'package:intl/intl.dart';
import 'package:curesage/features/main/controllers/history/history_controller.dart';
import 'package:permission_handler/permission_handler.dart';

class PdfExporter {
  static void showDownloadDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Download Medical History"),
        content: const Text("Do you want to download your medical history?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              exportToPdf();
            },
            child: const Text("Yes"),
          ),
        ],
      ),
    );
  }

  static Future<void> exportToPdf() async {
    final pdf = pw.Document();
    final controller = Get.put(MHistoryController());

    await controller.fetchAppointments();
    final appointments = controller.allAppointments;

    if (appointments.isEmpty) {
      Get.snackbar("No Data", "No medical history available to download.", snackPosition: SnackPosition.BOTTOM);
      return;
    }

    final font = await rootBundle.load("assets/fonts/Roboto-Regular.ttf");
    final boldFont = await rootBundle.load("assets/fonts/Roboto-Bold.ttf");
    final ttf = pw.Font.ttf(font);
    final boldTtf = pw.Font.ttf(boldFont);

    pdf.addPage(
      pw.Page(
        margin: const pw.EdgeInsets.all(24),
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Medical History", style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
              pw.SizedBox(height: 10),
              for (var appointment in appointments)
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      "Date: ${_formatDate(appointment['appointmentDate'])}",
                      style: pw.TextStyle(font: boldTtf, fontSize: 16, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.Text("Time: ${appointment['Time']}", style: pw.TextStyle(font: ttf)),
                    pw.Text("Illness: ${appointment['illness'] ?? "Not Specified"}"),
                    pw.SizedBox(height: 5),
                    pw.Text("Medicines:", style: pw.TextStyle(font: boldTtf, fontSize: 14)),
                    _buildMedicinesList(appointment['medicines'] as List<dynamic>?, ttf, boldTtf),
                    pw.Divider(),
                  ],
                ),
            ],
          );
        },
      ),
    );

    try {
      var status = await Permission.manageExternalStorage.request();
      if (status.isGranted) {
        final downloadsDir = Directory('/storage/emulated/0/Download/CureSage');
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }

        final filePath = '${downloadsDir.path}/medical_history.pdf';
        final file = File(filePath);
        await file.writeAsBytes(await pdf.save());

        Get.snackbar(
          "Success",
          "Medical history downloaded successfully!\nSaved to: $filePath",
          snackPosition: SnackPosition.BOTTOM,
        );
      } else {
        Get.snackbar(
          "Permission Denied",
          "Storage permission is required to save the PDF.",
          snackPosition: SnackPosition.BOTTOM,
        );
        openAppSettings(); // Opens settings to allow permission manually
      }
    } catch (e) {
      Get.snackbar("Error", "Failed to download medical history: $e", snackPosition: SnackPosition.BOTTOM);
    }
  }

  static pw.Widget _buildMedicinesList(List<dynamic>? medicines, pw.Font ttf, pw.Font boldTtf) {
    if (medicines == null || medicines.isEmpty) {
      return pw.Text("Not Specified", style: pw.TextStyle(font: ttf));
    }
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: medicines.map((medicine) {
        return pw.Container(
          padding: const pw.EdgeInsets.all(8),
          margin: const pw.EdgeInsets.symmetric(vertical: 4),
          decoration: pw.BoxDecoration(
            border: pw.Border.all(color: PdfColors.black, width: 0.5),
            borderRadius: pw.BorderRadius.circular(5),
          ),
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text("Name: ${medicine['name'] ?? 'Unknown'}", style: pw.TextStyle(font: boldTtf)),
              pw.Text("Quantity: ${medicine['quantity'] ?? 'N/A'}", style: pw.TextStyle(font: ttf)),
              pw.Text("Eating Time: ${medicine['eatingTime'] ?? 'N/A'}", style: pw.TextStyle(font: ttf)),
              pw.Text("Times: ${(medicine['times'] != null && medicine['times'].isNotEmpty) ? medicine['times'].join(', ') : 'N/A'}", style: pw.TextStyle(font: ttf)),
            ],
          ),
        );
      }).toList(),
    );
  }

  static String _formatDate(dynamic dateField) {
    if (dateField is Timestamp) {
      return DateFormat('dd-MM-yyyy').format(dateField.toDate());
    } else if (dateField is String) {
      return dateField;
    } else {
      return "Unknown Date";
    }
  }
}