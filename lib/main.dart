// Patient app - Home Blood Pressure Monitoring and Care Escalation System
// CAT304 Group 6
import 'package:material_ui/material_ui.dart';
import 'api.dart';
import 'pages/login_page.dart';
import 'pages/main_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSavedLogin();
  runApp(const PatientApp());
}

class PatientApp extends StatefulWidget {
  const PatientApp({super.key});

  @override
  State<PatientApp> createState() => _PatientAppState();
}

class _PatientAppState extends State<PatientApp> {
  bool loggedIn = token != null;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BP Monitor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1B4F72)),
        // bigger text, because many patients are older people
        textTheme: const TextTheme(
          bodyMedium: TextStyle(fontSize: 17),
          bodyLarge: TextStyle(fontSize: 18),
          titleMedium: TextStyle(fontSize: 18),
        ),
      ),
      home: loggedIn
          ? MainPage(onLogout: () => setState(() => loggedIn = false))
          : LoginPage(onLogin: () => setState(() => loggedIn = true)),
    );
  }
}