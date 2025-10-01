import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

final GoogleSignIn _googleSignIn = GoogleSignIn(scopes: ['email', 'profile']);

class SignupScreen extends StatefulWidget {
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();

  final String backendUrl = "http://10.0.2.2:8080/api"; // Android Emulator

  bool _loading = false;

  // Email regex
  final RegExp emailRegex = RegExp(
    r"^[a-zA-Z0-9]+([._%+-]?[a-zA-Z0-9]+)*@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$",
  );

  // Phone regex (10 digits)
  final RegExp phoneRegex = RegExp(r'^\d{10}$');

  // Email/Password Signup
  Future<void> signupWithEmail() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final response = await http.post(
      Uri.parse("$backendUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "firstName": _firstNameController.text.trim(),
        "lastName": _lastNameController.text.trim(),
        "email": _emailController.text.trim(),
        "phone": _phoneController.text.trim(),
        "password": _passwordController.text,
      }),
    );

    setState(() => _loading = false);

    final data = jsonDecode(response.body);
    print("Signup response: $data");

    if (data['success'] == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Signup successful!")));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: ${data['error'] ?? 'Unknown error'}")),
      );
    }
  }

  // Google Sign-In
  Future<void> signupWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return; // user cancelled

      final auth = await account.authentication;
      final idToken = auth.idToken;

      final response = await http.post(
        Uri.parse("$backendUrl/google-signup"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"idToken": idToken}),
      );

      final data = jsonDecode(response.body);
      if (data['success'] == true) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Google login success!")));
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Error: ${data['error'] ?? 'Unknown error'}")),
        );
      }
    } catch (e) {
      print("Google Sign-In error: $e");
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("Google Sign-In failed")));
    }
  }

  InputDecoration _inputDecoration(String label, String hint) {
    return InputDecoration(
      labelText: "$label *",
      hintText: hint,
      border: OutlineInputBorder(),
      errorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderSide: BorderSide(color: Colors.red, width: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Signup")),
      body: _loading
          ? Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  children: [
                    // First Name
                    TextFormField(
                      controller: _firstNameController,
                      decoration: _inputDecoration(
                        "First Name",
                        "Enter your first name",
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? "First name is required"
                          : null,
                    ),
                    SizedBox(height: 10),
                    // Last Name
                    TextFormField(
                      controller: _lastNameController,
                      decoration: _inputDecoration(
                        "Last Name",
                        "Enter your last name",
                      ),
                      validator: (v) => v == null || v.trim().isEmpty
                          ? "Last name is required"
                          : null,
                    ),
                    SizedBox(height: 10),
                    // Email
                    TextFormField(
                      controller: _emailController,
                      decoration: _inputDecoration(
                        "Email",
                        "Enter valid email",
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return "Email is required";
                        if (!emailRegex.hasMatch(v.trim()))
                          return "Enter a valid email address";
                        return null;
                      },
                    ),
                    SizedBox(height: 10),
                    // Phone
                    TextFormField(
                      controller: _phoneController,
                      decoration: _inputDecoration(
                        "Phone",
                        "Enter 10-digit phone number",
                      ),
                      keyboardType: TextInputType.phone,
                      validator: (v) {
                        if (v == null || v.trim().isEmpty)
                          return "Phone number is required";
                        if (!phoneRegex.hasMatch(v.trim()))
                          return "Enter valid 10-digit phone number";
                        return null;
                      },
                    ),
                    SizedBox(height: 10),
                    // Password
                    TextFormField(
                      controller: _passwordController,
                      decoration: _inputDecoration(
                        "Password",
                        "Enter password (min 6 chars)",
                      ),
                      obscureText: true,
                      validator: (v) {
                        if (v == null || v.isEmpty)
                          return "Password is required";
                        if (v.length < 6)
                          return "Password must be at least 6 characters";
                        return null;
                      },
                    ),
                    SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: signupWithEmail,
                      child: Text("Sign up with Email"),
                    ),
                    SizedBox(height: 20),
                    Divider(),
                    SizedBox(height: 20),
                    ElevatedButton.icon(
                      onPressed: signupWithGoogle,
                      icon: Icon(Icons.login),
                      label: Text("Sign in with Google"),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}
