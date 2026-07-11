import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart';

class AddAppointmentScreen extends StatefulWidget {
  const AddAppointmentScreen({super.key});

  @override
  State<AddAppointmentScreen> createState() => _AddAppointmentScreenState();
}

class _AddAppointmentScreenState extends State<AddAppointmentScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController doctorController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController timeController = TextEditingController();

  Future<void> addAppointment() async {
    if (nameController.text.isEmpty ||
        doctorController.text.isEmpty ||
        dateController.text.isEmpty ||
        timeController.text.isEmpty) {
      showMsg("Please fill all fields");
      return;
    }

    try {
      var response = await http.post(
        Uri.parse("${Config.baseUrl}/addAppointment"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": UserSession.userId, // ✅ MUST
          "name": nameController.text.trim(),
          "doctor": doctorController.text.trim(),
          "date": dateController.text.trim(),
          "time": timeController.text.trim(),
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        showMsg("Appointment Added Successfully");

        // clear fields
        nameController.clear();
        doctorController.clear();
        dateController.clear();
        timeController.clear();

        Navigator.pop(context);
      } else {
        showMsg("Failed to add appointment");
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
    doctorController.dispose();
    dateController.dispose();
    timeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Add Appointment")),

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
              controller: doctorController,
              decoration: const InputDecoration(
                labelText: "Doctor Name",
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
            const SizedBox(height: 10),

            TextField(
              controller: timeController,
              decoration: const InputDecoration(
                labelText: "Time",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addAppointment,
              child: const Text("Save Appointment"),
            ),
          ],
        ),
      ),
    );
  }
}
