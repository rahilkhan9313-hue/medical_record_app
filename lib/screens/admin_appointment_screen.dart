import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/config.dart';

class AdminAppointmentScreen extends StatefulWidget {
  const AdminAppointmentScreen({super.key});

  @override
  State<AdminAppointmentScreen> createState() => _AdminAppointmentScreenState();
}

class _AdminAppointmentScreenState extends State<AdminAppointmentScreen> {
  List appointments = [];

  Future<void> fetchAppointments() async {
    final res = await http.get(Uri.parse("${Config.baseUrl}/all-appointments"));

    if (res.statusCode == 200) {
      setState(() {
        appointments = jsonDecode(res.body);
      });
    }
  }

  Future<void> deleteAppointment(String id) async {
    await http.delete(Uri.parse("${Config.baseUrl}/deleteAppointment/$id"));
    fetchAppointments();
  }

  Future<void> updateAppointment(
    String id,
    String name,
    String doctor,
    String date,
    String time,
  ) async {
    final res = await http.put(
      Uri.parse("${Config.baseUrl}/updateAppointment/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "doctor": doctor,
        "date": date,
        "time": time,
      }),
    );

    if (res.statusCode == 200) {
      showMsg("Updated ✅");
      fetchAppointments();
    } else {
      showMsg("Update Failed ❌");
    }
  }

  void showEditDialog(Map data) {
    final name = TextEditingController(text: data['name']);
    final doctor = TextEditingController(text: data['doctor']);
    final date = TextEditingController(text: data['date']);
    final time = TextEditingController(text: data['time']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Appointment"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: doctor,
                decoration: const InputDecoration(labelText: "Doctor"),
              ),
              TextField(
                controller: date,
                decoration: const InputDecoration(labelText: "Date"),
              ),
              TextField(
                controller: time,
                decoration: const InputDecoration(labelText: "Time"),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              updateAppointment(
                data['_id'].toString(),
                name.text.trim(),
                doctor.text.trim(),
                date.text.trim(),
                time.text.trim(),
              );
              Navigator.pop(context);
            },
            child: const Text("Update"),
          ),
        ],
      ),
    );
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void initState() {
    super.initState();
    fetchAppointments();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Appointments")),
      body: appointments.isEmpty
          ? const Center(child: Text("No Appointments"))
          : ListView.builder(
              itemCount: appointments.length,
              itemBuilder: (context, i) {
                final a = appointments[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(a['name']),
                    subtitle: Text(
                      "Doctor: ${a['doctor']}\nDate: ${a['date']} Time: ${a['time']}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showEditDialog(a),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              deleteAppointment(a['_id'].toString()),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
