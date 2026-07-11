import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/config.dart';

class AdminReportScreen extends StatefulWidget {
  const AdminReportScreen({super.key});

  @override
  State<AdminReportScreen> createState() => _AdminReportScreenState();
}

class _AdminReportScreenState extends State<AdminReportScreen> {
  List reports = [];

  Future<void> fetchReports() async {
    final res = await http.get(Uri.parse("${Config.baseUrl}/all-reports"));

    if (res.statusCode == 200) {
      setState(() {
        reports = jsonDecode(res.body);
      });
    }
  }

  Future<void> deleteReport(String id) async {
    await http.delete(Uri.parse("${Config.baseUrl}/deleteReport/$id"));
    fetchReports();
  }

  Future<void> updateReport(
    String id,
    String name,
    String type,
    String result,
    String date,
  ) async {
    final res = await http.put(
      Uri.parse("${Config.baseUrl}/updateReport/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "type": type,
        "result": result,
        "date": date,
      }),
    );

    if (res.statusCode == 200) {
      showMsg("Updated ✅");
      fetchReports();
    } else {
      showMsg("Update Failed ❌");
    }
  }

  void showEditDialog(Map r) {
    final name = TextEditingController(text: r['name']);
    final type = TextEditingController(text: r['type']);
    final result = TextEditingController(text: r['result']);
    final date = TextEditingController(text: r['date']);

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Report"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: name,
                decoration: const InputDecoration(labelText: "Name"),
              ),
              TextField(
                controller: type,
                decoration: const InputDecoration(labelText: "Type"),
              ),
              TextField(
                controller: result,
                decoration: const InputDecoration(labelText: "Result"),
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
              updateReport(
                r['_id'].toString(),
                name.text.trim(),
                type.text.trim(),
                result.text.trim(),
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
    fetchReports();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("All Reports")),
      body: reports.isEmpty
          ? const Center(child: Text("No Reports"))
          : ListView.builder(
              itemCount: reports.length,
              itemBuilder: (context, i) {
                final r = reports[i];
                return Card(
                  margin: const EdgeInsets.all(10),
                  child: ListTile(
                    title: Text(r['name']),
                    subtitle: Text(
                      "Type: ${r['type']}\nResult: ${r['result']}\nDate: ${r['date']}",
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => showEditDialog(r),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteReport(r['_id'].toString()),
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
