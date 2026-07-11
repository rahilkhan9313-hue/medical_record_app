import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/config.dart';

class AdminRecordScreen extends StatefulWidget {
  const AdminRecordScreen({super.key});

  @override
  State<AdminRecordScreen> createState() => _AdminRecordScreenState();
}

class _AdminRecordScreenState extends State<AdminRecordScreen> {
  List records = [];

  // 🔥 FETCH ALL RECORDS
  Future<void> fetchRecords() async {
    final res = await http.get(Uri.parse("${Config.baseUrl}/all-records"));

    if (res.statusCode == 200) {
      setState(() {
        records = jsonDecode(res.body);
      });
    }
  }

  // 🔥 DELETE
  Future<void> deleteRecord(String id) async {
    await http.delete(Uri.parse("${Config.baseUrl}/delete/$id"));
    fetchRecords();
  }

  // 🔥 UPDATE
  Future<void> updateRecord(
    String id,
    String name,
    String disease,
    String date,
  ) async {
    final res = await http.put(
      Uri.parse("${Config.baseUrl}/updateRecord/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"name": name, "disease": disease, "date": date}),
    );

    if (res.statusCode == 200) {
      showMsg("Updated ✅");
      fetchRecords();
    } else {
      showMsg("Update Failed ❌");
    }
  }

  // 🔥 EDIT DIALOG
  void showEditDialog(Map record) {
    final name = TextEditingController(text: record['name']);
    final disease = TextEditingController(text: record['disease']);
    final date = TextEditingController(text: record['date']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Record"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: disease,
                decoration: const InputDecoration(labelText: "Disease"),
              ),
              TextField(
                controller: date,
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
                record['_id'].toString(),
                name.text.trim(),
                disease.text.trim(),
                date.text.trim(),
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
    fetchRecords();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Records")),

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
                          onPressed: () => showEditDialog(record),
                        ),

                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () =>
                              deleteRecord(record['_id'].toString()),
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
