import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../utils/user_session.dart';
import '../utils/config.dart';

class ViewReportScreen extends StatefulWidget {
  const ViewReportScreen({super.key});

  @override
  State<ViewReportScreen> createState() => _ViewReportScreenState();
}

class _ViewReportScreenState extends State<ViewReportScreen> {
  List reports = [];
  bool isLoading = true;

  // 🔥 FETCH
  Future<void> fetchReports() async {
    try {
      final response = await http.get(
        Uri.parse("${Config.baseUrl}/reports/${UserSession.userId}"),
      );

      if (response.statusCode == 200) {
        setState(() {
          reports = jsonDecode(response.body);
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      setState(() => isLoading = false);
      showMsg("Error loading reports");
    }
  }

  // 🔥 DELETE
  Future<void> deleteReport(String id) async {
    await http.delete(Uri.parse("${Config.baseUrl}/deleteReport/$id"));
    fetchReports();
  }

  // 🔥 UPDATE
  Future<void> updateReport(
    String id,
    String name,
    String type,
    String result,
    String date,
  ) async {
    await http.put(
      Uri.parse("${Config.baseUrl}/updateReport/$id"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "userId": UserSession.userId,
        "name": name,
        "type": type,
        "result": result, // ✅ FIXED (missing tha)
        "date": date,
      }),
    );

    fetchReports();
  }

  // 🔥 EDIT DIALOG
  void showEditDialog(Map data) {
    final nameController = TextEditingController(text: data['name'] ?? "");
    final typeController = TextEditingController(text: data['type'] ?? "");
    final resultController = TextEditingController(text: data['result'] ?? "");
    final dateController = TextEditingController(text: data['date'] ?? "");

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Update Report"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Patient Name"),
            ),
            TextField(
              controller: typeController,
              decoration: const InputDecoration(labelText: "Report Type"),
            ),
            TextField(
              controller: resultController,
              decoration: const InputDecoration(labelText: "Result"),
            ),
            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: "Date"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              updateReport(
                data['_id'],
                nameController.text.trim(),
                typeController.text.trim(),
                resultController.text.trim(),
                dateController.text.trim(),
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
      appBar: AppBar(title: const Text("Reports")),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : reports.isEmpty
          ? const Center(child: Text("No Reports Found"))
          : RefreshIndicator(
              onRefresh: fetchReports,
              child: ListView.builder(
                itemCount: reports.length,
                itemBuilder: (context, index) {
                  final data = reports[index];

                  return Card(
                    margin: const EdgeInsets.all(10),
                    child: ListTile(
                      title: Text(data['name'] ?? ""),
                      subtitle: Text(
                        "Type: ${data['type'] ?? ""}\nResult: ${data['result'] ?? ""}\nDate: ${data['date'] ?? ""}",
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
                            onPressed: () => deleteReport(data['_id']),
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
