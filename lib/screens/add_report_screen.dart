import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart';

class AddReportScreen extends StatefulWidget {
  const AddReportScreen({super.key});

  @override
  State<AddReportScreen> createState() => _AddReportScreenState();
}

class _AddReportScreenState extends State<AddReportScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController typeController = TextEditingController();
  final TextEditingController resultController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  Future<void> addReport() async {
    if (nameController.text.isEmpty ||
        typeController.text.isEmpty ||
        resultController.text.isEmpty ||
        dateController.text.isEmpty) {
      showMsg("Please fill all fields");
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("${Config.baseUrl}/addReport"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": UserSession.userId, // ✅ MUST
          "name": nameController.text.trim(),
          "type": typeController.text.trim(),
          "result": resultController.text.trim(),
          "date": dateController.text.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showMsg("Report Added Successfully");

        // clear fields
        nameController.clear();
        typeController.clear();
        resultController.clear();
        dateController.clear();

        Navigator.pop(context);
      } else {
        showMsg("Failed to add report");
      }
    } catch (e) {
      showMsg("Server Error");
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    nameController.dispose();
    typeController.dispose();
    resultController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Report")),

      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: "Patient Name",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: typeController,
              decoration: const InputDecoration(
                labelText: "Report Type",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: resultController,
              decoration: const InputDecoration(
                labelText: "Result",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),

            TextField(
              controller: dateController,
              decoration: const InputDecoration(
                labelText: "Date",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addReport,
              child: const Text("Save Report"),
            ),
          ],
        ),
      ),
    );
  }
}
