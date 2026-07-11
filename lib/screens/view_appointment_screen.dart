import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart';

class ViewAppointmentScreen extends StatefulWidget {
  const ViewAppointmentScreen({super.key});

  @override
  State<ViewAppointmentScreen> createState() => _ViewAppointmentScreenState();
}

class _ViewAppointmentScreenState extends State<ViewAppointmentScreen> {
  List appointments = [];
  bool isLoading = true;

  // 🔥 FETCH
  Future<void> fetchAppointments() async {
    try {
      final response = await http.get(
        Uri.parse("${Config.baseUrl}/appointments/${UserSession.userId}"),
      );

      if (response.statusCode == 200) {
        setState(() {
          appointments = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
        showMsg("Failed to load data");
      }
    } catch (e) {
      setState(() => isLoading = false);
      showMsg("Error loading data");
    }
  }

  // 🔥 DELETE
  Future<void> deleteAppointment(String id) async {
    try {
      final res = await http.delete(
        Uri.parse("${Config.baseUrl}/deleteAppointment/$id"),
      );

      if (res.statusCode == 200) {
        showMsg("Deleted successfully");
        fetchAppointments();
      } else {
        showMsg("Delete failed");
      }
    } catch (e) {
      showMsg("Error deleting");
    }
  }

  // 🔥 UPDATE (FIXED)
  Future<void> updateAppointment(
    String id,
    String name,
    String doctor,
    String date,
    String time,
  ) async {
    try {
      final res = await http.put(
        Uri.parse("${Config.baseUrl}/updateAppointment/$id"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": UserSession.userId,
          "name": name,
          "doctor": doctor,
          "date": date,
          "time": time,
        }),
      );

      if (res.statusCode == 200) {
        showMsg("Updated successfully ✅");
        fetchAppointments();
      } else {
        showMsg("Update failed ❌");
      }
    } catch (e) {
      showMsg("Error updating");
    }
  }

  // 🔥 EDIT DIALOG
  void showEditDialog(Map data) {
    final nameController = TextEditingController(text: data['name'] ?? "");
    final doctorController = TextEditingController(text: data['doctor'] ?? "");
    final dateController = TextEditingController(text: data['date'] ?? "");
    final timeController = TextEditingController(text: data['time'] ?? "");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Appointment"),
        content: SingleChildScrollView(
          // 🔥 FIX overflow
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: doctorController,
                decoration: const InputDecoration(labelText: "Doctor"),
              ),
              TextField(
                controller: dateController,
                decoration: const InputDecoration(labelText: "Date"),
              ),
              TextField(
                controller: timeController,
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
                data['_id'].toString(), // 🔥 FIX ensure string
                nameController.text.trim(),
                doctorController.text.trim(),
                dateController.text.trim(),
                timeController.text.trim(),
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
      appBar: AppBar(title: const Text("Appointments")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : appointments.isEmpty
          ? const Center(child: Text("No Appointments Found"))
          : RefreshIndicator(
              onRefresh: fetchAppointments,
              child: ListView.builder(
                itemCount: appointments.length,
                itemBuilder: (context, index) {
                  final data = appointments[index];

                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: ListTile(
                      title: Text(data['name'] ?? ""),
                      subtitle: Text(
                        "Doctor: ${data['doctor'] ?? ""}\nDate: ${data['date'] ?? ""} Time: ${data['time'] ?? ""}",
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.blue),
                            onPressed: () => showEditDialog(data),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () =>
                                deleteAppointment(data['_id'].toString()),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
    );
  }
}
