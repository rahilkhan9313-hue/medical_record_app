import 'package:flutter/material.dart';
import 'view_records_screen.dart';
import '../utils/user_session.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // 🔥 APPBAR
      appBar: AppBar(
        title: const Text("Dashboard"),
        centerTitle: true,

        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(colors: [Colors.blue, Colors.indigo]),
          ),
        ),

        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/profile');
            },
            icon: const Icon(Icons.person),
          ),
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, '/settings');
            },
            icon: const Icon(Icons.settings),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              showLogoutDialog(context);
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const SizedBox(height: 10),

            const Text(
              "Welcome 👋",
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                children: [
                  buildCard(
                    context,
                    "Patient Records",
                    Icons.folder,
                    Colors.blue,
                  ),

                  buildCard(context, "Add Record", Icons.add, Colors.green),

                  buildCard(
                    context,
                    "Appointments",
                    Icons.calendar_today,
                    Colors.orange,
                  ),

                  buildCard(
                    context,
                    "Reports",
                    Icons.description,
                    Colors.purple,
                  ),

                  if (UserSession.role == "admin")
                    buildCard(
                      context,
                      "Admin Panel",
                      Icons.admin_panel_settings,
                      Colors.red,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🔥 CARD UI
  Widget buildCard(
    BuildContext context,
    String title,
    IconData icon,
    Color color,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () {
        if (title == "Add Record") {
          Navigator.pushNamed(context, '/addRecord');
        } else if (title == "Patient Records") {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ViewRecordsScreen()),
          );
        } else if (title == "Appointments") {
          showAppointmentSheet(context);
        } else if (title == "Reports") {
          showReportSheet(context);
        } else if (title == "Admin Panel") {
          Navigator.pushNamed(context, '/admin');
        }
      },
      child: Card(
        elevation: 6,
        shadowColor: color.withOpacity(0.4),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            gradient: LinearGradient(
              colors: [color.withOpacity(0.2), color.withOpacity(0.05)],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 45, color: color),

              const SizedBox(height: 10),

              Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔥 APPOINTMENT SHEET
  void showAppointmentSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("Add Appointment"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/addAppointment');
              },
            ),

            ListTile(
              leading: const Icon(Icons.list),
              title: const Text("View Appointments"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/viewAppointment');
              },
            ),
          ],
        );
      },
    );
  }

  // 🔥 REPORT SHEET
  void showReportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.add),
              title: const Text("Add Report"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/addReport');
              },
            ),

            ListTile(
              leading: const Icon(Icons.list),
              title: const Text("View Reports"),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/viewReport');
              },
            ),
          ],
        );
      },
    );
  }

  // 🔥 LOGOUT
  void showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Logout"),
        content: const Text("Are you sure you want to logout?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),

          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(context);

              Navigator.pushNamedAndRemoveUntil(
                context,
                '/login',
                (route) => false,
              );
            },
            child: const Text("Logout"),
          ),
        ],
      ),
    );
  }
}
