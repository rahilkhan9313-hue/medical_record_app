import 'package:flutter/material.dart';

// SCREENS
import 'screens/login_screen.dart';
import 'screens/signup_screen.dart';
import 'screens/home_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/add_record_screen.dart';
import 'screens/admin_screen.dart';
import 'screens/add_appointment_screen.dart';
import 'screens/view_appointment_screen.dart';
import 'screens/add_report_screen.dart';
import 'screens/view_report_screen.dart';

void main() {
  runApp(MyApp());
}

class MyApp extends StatefulWidget {
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool isDark = false;

  void toggleTheme(bool value) {
    setState(() {
      isDark = value;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: isDark ? ThemeData.dark() : ThemeData.light(),

      initialRoute: '/login',

      routes: {
        '/login': (context) => const LoginScreen(),
        '/signup': (context) => SignupScreen(),

        '/home': (context) => const HomeScreen(), // ✅ FIXED

        '/profile': (context) => ProfileScreen(),

        '/settings': (context) =>
            SettingsScreen(toggleTheme: toggleTheme, isDark: isDark),

        '/addRecord': (context) => AddRecordScreen(),
        '/admin': (context) => const AdminScreen(),

        // APPOINTMENT
        '/addAppointment': (context) => AddAppointmentScreen(),
        '/viewAppointment': (context) => ViewAppointmentScreen(),

        // REPORT
        '/addReport': (context) => AddReportScreen(),
        '/viewReport': (context) => ViewReportScreen(),
        '/admin': (context) => AdminScreen(),
      },
    );
  }
}
