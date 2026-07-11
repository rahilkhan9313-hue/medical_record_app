import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart'; // ✅ ADD

class AddRecordScreen extends StatefulWidget {
  const AddRecordScreen({super.key});

  @override
  State<AddRecordScreen> createState() => _AddRecordScreenState();
}

class _AddRecordScreenState extends State<AddRecordScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController diseaseController = TextEditingController();
  final TextEditingController dateController = TextEditingController();

  Future<void> addRecord() async {
    if (nameController.text.isEmpty ||
        diseaseController.text.isEmpty ||
        dateController.text.isEmpty) {
      showMsg("Please fill all fields");
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("${Config.baseUrl}/add"), // ✅ FIXED
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": UserSession.userId,
          "name": nameController.text,
          "disease": diseaseController.text,
          "date": dateController.text,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showMsg("Record Added Successfully");

        nameController.clear();
        diseaseController.clear();
        dateController.clear();

        Navigator.pop(context);
      } else {
        showMsg("Failed to add record");
      }
    } catch (e) {
      showMsg("Server Error: $e");
    }
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    nameController.dispose();
    diseaseController.dispose();
    dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Record")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Name"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: diseaseController,
              decoration: const InputDecoration(labelText: "Disease"),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: "Date"),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: addRecord,
              child: const Text("Save Record"),
            ),
          ],
        ),
      ),
    );
  }
}
