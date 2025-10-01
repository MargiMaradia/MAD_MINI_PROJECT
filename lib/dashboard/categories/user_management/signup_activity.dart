import 'package:flutter/material.dart';

class SignupActivity extends StatefulWidget {
  const SignupActivity({super.key});

  @override
  State<SignupActivity> createState() => _SignupActivityState();
}

class _SignupActivityState extends State<SignupActivity> {
  final _formKey = GlobalKey<FormState>();
  String email = "", password = "", confirmPassword = "";

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("User Signup")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                decoration: const InputDecoration(labelText: "Email"),
                onChanged: (val) => setState(() => email = val),
                validator: (val) =>
                val == null || val.isEmpty ? "Enter an email" : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: true,
                decoration: const InputDecoration(labelText: "Password"),
                onChanged: (val) => setState(() => password = val),
                validator: (val) => val != null && val.length < 6
                    ? "Password must be 6+ chars"
                    : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                obscureText: true,
                decoration:
                const InputDecoration(labelText: "Confirm Password"),
                onChanged: (val) => setState(() => confirmPassword = val),
                validator: (val) => val != password
                    ? "Passwords do not match"
                    : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  if (_formKey.currentState!.validate()) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text("User Registered: $email")),
                    );
                  }
                },
                child: const Text("Signup"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
