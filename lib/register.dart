import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class Register extends StatefulWidget {
  const Register({super.key});

  @override
  State<Register> createState() => _RegisterState();
}

class _RegisterState extends State<Register> {
  final GlobalKey<FormState> myKey = GlobalKey<FormState>();
  
  final TextEditingController _nationalIdController = TextEditingController();
  final TextEditingController _birthdayController = TextEditingController();
  final TextEditingController _idCardNumberController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  bool _isLoading = false;

  @override
  void dispose() {
    _nationalIdController.dispose();
    _birthdayController.dispose();
    _idCardNumberController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime(2000),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF193155),
              onPrimary: Colors.white,
              onSurface: Color(0xFF193155),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _birthdayController.text =
            "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
      });
    }
  }

  Future<void> _registerUser() async {
    if (myKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      try {
        final userCredential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: _emailController.text.trim(),
          password: _passwordController.text.trim(),
        );

        await FirebaseFirestore.instance.collection('Users').doc(userCredential.user!.uid).set({
          'uid': userCredential.user!.uid,
          'Cid': _idCardNumberController.text.trim(),
          'Nid': _nationalIdController.text.trim(),
          'birthday': _birthdayController.text.trim(),
          'email': _emailController.text.trim(),
          'phoneNum': _phoneController.text.trim(),
        });

        if (mounted) Navigator.pushReplacementNamed(context, 'login');
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Error: $e"), backgroundColor: Colors.red));
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            child: Form(
              key: myKey,
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset('assets/logo-svg.svg', width: 80, height: 80, color: Colors.black),
                      const SizedBox(width: 15),
                      const Text("Register", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 32, color: Colors.white)),
                    ],
                  ),
                  const SizedBox(height: 40),
                  
                  _buildTextField(
                    controller: _nationalIdController,
                    label: 'National ID',
                    icon: Icons.badge_outlined,
                    keyboardType: TextInputType.number,
                    maxLength: 10,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter National ID';
                      if (!RegExp(r'^\d{10}$').hasMatch(value)) return 'Must be 10 digits';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _phoneController,
                    label: 'Phone Number',
                    icon: Icons.phone,
                    keyboardType: TextInputType.phone,
                    maxLength: 10,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter phone number';
                      if (!RegExp(r'^(077|078|079)\d{7}$').hasMatch(value)) return 'Invalid Jordanian number';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _emailController,
                    label: 'Email',
                    icon: Icons.email,
                    keyboardType: TextInputType.emailAddress,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter email';
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$').hasMatch(value)) return 'Invalid email format';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _birthdayController,
                    label: 'Birthday',
                    icon: Icons.calendar_month,
                    readOnly: true,
                    onTap: () => _selectDate(context),
                    validator: (value) => (value == null || value.isEmpty) ? 'Select birthday' : null,
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _idCardNumberController,
                    label: 'ID Card Number',
                    icon: Icons.confirmation_num_outlined,
                    maxLength: 8,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter card ID';
                      if (!RegExp(r'^[A-Z]{3}[0-9]{5}$').hasMatch(value)) return 'Format: AAA12345';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _passwordController,
                    label: 'Password',
                    icon: Icons.lock_outline,
                    obscureText: true,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Enter password';
                      if (value.length < 8) return 'Min 8 characters';
                      if (!RegExp(r'(?=.*[A-Z])(?=.*[0-9])(?=.*[@$!%*?&])').hasMatch(value)) return 'Needs Uppercase, Number & Symbol';
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  _buildTextField(
                    controller: _confirmPasswordController,
                    label: 'Confirm Password',
                    icon: Icons.lock,
                    obscureText: true,
                    validator: (value) {
                      if (value != _passwordController.text) return 'Passwords mismatch';
                      return null;
                    },
                  ),
                  const SizedBox(height: 40),

                  SizedBox(
                    width: double.infinity, height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF193155),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: _isLoading ? null : _registerUser,
                      child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text('Sign up', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text("Already have an account? ", style: TextStyle(color: Colors.white70)),
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(context, 'login'),
                        child: const Text('Login', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, decoration: TextDecoration.underline)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
    int? maxLength,
    bool readOnly = false,
    VoidCallback? onTap,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      maxLength: maxLength,
      readOnly: readOnly,
      onTap: onTap,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(color: Color(0xFF193155), fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        prefixIcon: Icon(icon, color: const Color(0xFF193155)),
        hintText: label,
        floatingLabelBehavior: FloatingLabelBehavior.never,
        counterText: "",
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: const BorderSide(color: Color(0xFF193155), width: 2)),
        errorStyle: const TextStyle(color: Color.fromARGB(255, 88, 20, 20), fontWeight: FontWeight.bold),
      ),
      validator: validator,
    );
  }
}