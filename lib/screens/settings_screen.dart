import 'package:flutter/material.dart';

class SettingsScreen extends StatelessWidget {
  final Function(bool) toggleTheme;
  final bool isDark;

  const SettingsScreen({
    super.key,
    required this.toggleTheme,
    required this.isDark,
  });

  void logout(BuildContext context) {
    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Settings"), centerTitle: true),

      body: Padding(
        padding: const EdgeInsets.all(15),
        child: Column(
          children: [
            // 🔥 DARK MODE
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.dark_mode),
                title: const Text("Dark Mode"),
                trailing: Switch(value: isDark, onChanged: toggleTheme),
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 APP INFO
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 3,
              child: const ListTile(
                leading: Icon(Icons.info),
                title: Text("App Version"),
                subtitle: Text("v1.0.0"),
              ),
            ),

            const SizedBox(height: 10),

            // 🔥 LOGOUT
            Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
              elevation: 3,
              child: ListTile(
                leading: const Icon(Icons.logout, color: Colors.red),
                title: const Text("Logout"),
                onTap: () => logout(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
