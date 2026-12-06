import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../controllers/auth_controller.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final name = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  final confirm = TextEditingController();

  @override
  void dispose() {
    name.dispose();
    email.dispose();
    password.dispose();
    confirm.dispose();
    super.dispose();
  }

  Widget field(
    TextEditingController controller,
    String hint,
    IconData icon, {
    bool secret = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        obscureText: secret,
        decoration: InputDecoration(
          hintText: hint,
          prefixIcon: Icon(icon),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();

    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Center(
              child: CircleAvatar(
                radius: 35,
                backgroundColor: Color(0xFF1C1C27),
                child: Icon(
                  Icons.person_add_alt_1,
                  color: Color(0xFFE50914),
                  size: 35,
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Text(
              'Create Account',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.bold,
              ),
            ),

            const Text(
              'Join CinePlus and book your favourite movies.',
              style: TextStyle(color: Colors.grey),
            ),

            const SizedBox(height: 25),

            field(name, 'Full Name', Icons.person_outline),
            field(email, 'Email Address', Icons.email_outlined),
            field(password, 'Password', Icons.lock_outline,
                secret: true),
            field(confirm, 'Confirm Password', Icons.verified_user,
                secret: true),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: auth.isLoading ? null : () async {
                if (name.text.trim().isEmpty ||
                    !email.text.contains('@') ||
                    password.text.length < 6 ||
                    password.text != confirm.text) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Check your registration details'),
                    ),
                  );
                  return;
                }

                final success = await auth.register(
                  name.text.trim(),
                  email.text.trim(),
                  password.text,
                );

                if (!context.mounted) return;

                if (success) {
                  Navigator.pop(context);
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(auth.error)),
                  );
                }
              },
              child: auth.isLoading
                  ? const CircularProgressIndicator()
                  : const Text('CREATE ACCOUNT'),
            ),
          ],
        ),
      ),
    );
  }
}