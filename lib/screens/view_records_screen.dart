import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart';

class ViewRecordsScreen extends StatefulWidget {
  const ViewRecordsScreen({super.key});

  @override
  State<ViewRecordsScreen> createState() => _ViewRecordsScreenState();
}

class _ViewRecordsScreenState extends State<ViewRecordsScreen> {
  List records = [];

  // 🔥 FETCH RECORDS
  Future<void> fetchRecords() async {
    try {
      final response = await http.get(
        Uri.parse("${Config.baseUrl}/records/${UserSession.userId}"),
      );

      if (response.statusCode == 200) {
        setState(() {
          records = jsonDecode(response.body);
        });
      }
    } catch (e) {
      print(e);
    }
  }

  // 🔥 DELETE
  Future<void> deleteRecord(String id) async {
    await http.delete(Uri.parse("${Config.baseUrl}/delete/$id"));
    fetchRecords();
  }

  // 🔥 UPDATE (FIXED)
  Future<void> updateRecord(
    String id,
    String name,
    String disease,
    String date,
  ) async {
    try {
      final res = await http.put(
        Uri.parse("${Config.baseUrl}/updateRecord/$id"), // ✅ FIXED URL
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "userId": UserSession.userId,
          "name": name,
          "disease": disease,
          "date": date,
        }),
      );

      if (res.statusCode == 200) {
        showMsg("Updated successfully ✅");
        fetchRecords();
      } else {
        showMsg("Update failed ❌");
      }
    } catch (e) {
      showMsg("Error updating");
    }
  }

  // 🔥 EDIT DIALOG
  void showEditDialog(Map record) {
    final nameController = TextEditingController(text: record['name'] ?? "");
    final diseaseController = TextEditingController(
      text: record['disease'] ?? "",
    );
    final dateController = TextEditingController(text: record['date'] ?? "");

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Edit Record"),
          content: SingleChildScrollView(
            // ✅ FIX overflow
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: diseaseController,
                  decoration: const InputDecoration(labelText: "Disease"),
                ),
                TextField(
                  controller: dateController,
                  decoration: const InputDecoration(labelText: "Date"),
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
                updateRecord(
                  record['_id'].toString(), // ✅ ensure string
                  nameController.text.trim(),
                  diseaseController.text.trim(),
                  dateController.text.trim(),
                );
                Navigator.pop(context);
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  void showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void initState() {
    super.initState();
    fetchRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Patient Records")),
      body: records.isEmpty
          ? const Center(child: Text("No Records Found"))
          : ListView.builder(
              itemCount: records.length,
              itemBuilder: (context, index) {
                final record = records[index];

                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(record['name'] ?? ""),
                    subtitle: Text(
                      "Disease: ${record['disease'] ?? ""}\nDate: ${record['date'] ?? ""}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () {
                            showEditDialog(record);
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            deleteRecord(record['_id'].toString());
                          },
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
