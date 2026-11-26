import 'package:material_ui/material_ui.dart';
import '../api.dart';

class LoginPage extends StatefulWidget {
  final VoidCallback onLogin;
  const LoginPage({super.key, required this.onLogin});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  String error = '';
  bool busy = false;

  Future<void> login() async {
    setState(() {
      error = '';
      busy = true;
    });
    try {
      final data = await apiPost('/auth/login', {
        'email': emailController.text,
        'password': passwordController.text,
      });
      if (data['user']['role'] != 'patient') {
        setState(() => error = 'This app is for patients. Please use a patient account.');
      } else {
        await saveLogin(data['token'], data['user']);
        widget.onLogin();
      }
    } on ApiError catch (e) {
      setState(() => error = e.message);
    }
    if (mounted) setState(() => busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.favorite, size: 64, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 8),
              const Text('BP Monitor', style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold)),
              const Text('Patient app'),
              const SizedBox(height: 24),
              TextField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password', border: OutlineInputBorder()),
                onSubmitted: (_) => login(),
              ),
              const SizedBox(height: 12),
              if (error != '') Text(error, style: const TextStyle(color: Colors.red)),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: FilledButton(
                  onPressed: busy ? null : login,
                  child: const Text('Log in', style: TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(height: 12),
              const Text('Demo: meiling@demo.com / password123', style: TextStyle(fontSize: 13, color: Colors.grey)),
            ]),
          ),
        ),
      ),
    );
  }
}