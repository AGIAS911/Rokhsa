import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final GlobalKey<FormState> myKey = GlobalKey<FormState>();
  final TextEditingController _nidController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _isLoading = false;
  bool _isPasswordVisible = false;

  @override
  void dispose() {
    _nidController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginWithNid() async {
    if (!myKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final nid = _nidController.text.trim();
      final password = _passwordController.text.trim();
      final userSnapshot = await FirebaseFirestore.instance
          .collection('Users')
          .where('Nid', isEqualTo: nid)
          .limit(1)
          .get();
      if (userSnapshot.docs.isEmpty) {
        throw FirebaseAuthException(code: 'user-not-found', message: 'No account found.');
      }
      final registeredEmail = userSnapshot.docs.first.data()['email'];
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: registeredEmail,
        password: password,
      );
      if (mounted) Navigator.pushReplacementNamed(context, 'home');
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? 'Login failed', Colors.red);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: color),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Container(
          width: MediaQuery.of(context).size.width,
          height: MediaQuery.of(context).size.height > 800 ? MediaQuery.of(context).size.height : 800,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)],
            ),
          ),
          child: SafeArea(
            child: Form(
              key: myKey,
              child: Column(
                children: [
                  const SizedBox(height: 50),
                  Image.asset('assets/log-re.png', height: 150, width: 250),
                  const SizedBox(height: 20),
                  const Text(
                    'Driver & Vehicle Licensing Department',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: TextFormField(
                      controller: _nidController,
                      maxLength: 10,
                      keyboardType: TextInputType.number,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: const TextStyle(color: Color(0xFF193155), fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        fillColor: Colors.white.withOpacity(0.9),
                        filled: true,
                        counterText: "",
                        prefixIcon: const Icon(Icons.person, color: Color(0xFF193155)),
                        hintText: 'National Id',
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: Color(0xFF193155), width: 2),
                        ),
                      ),
                      validator: (value) => (value == null || value.length != 10) ? 'Enter 10-digit ID' : null,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 25),
                    child: TextFormField(
                      controller: _passwordController,
                      obscureText: !_isPasswordVisible,
                      maxLength: 15,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      style: const TextStyle(color: Color(0xFF193155), fontWeight: FontWeight.bold),
                      decoration: InputDecoration(
                        fillColor: Colors.white.withOpacity(0.9),
                        filled: true,
                        counterText: "",
                        prefixIcon: const Icon(Icons.lock, color: Color(0xFF193155)),
                        suffixIcon: IconButton(
                          icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off, color: const Color(0xFF193155)),
                          onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                        ),
                        hintText: 'Password',
                        floatingLabelBehavior: FloatingLabelBehavior.never,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(15),
                          borderSide: const BorderSide(color: Color(0xFF193155), width: 2),
                        ),
                      ),
                      validator: (value) => (value == null || value.isEmpty) ? "Enter password" : null,
                    ),
                  ),

                  // --- هاد الجزء اللي كان ناقص ورجعناه ---
                  Padding(
                    padding: const EdgeInsets.only(right: 25, top: 5),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () => Navigator.pushNamed(context, 'forgetPassword'),
                        child: const Text(
                          'Forget Password?',
                          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 15),
                        ),
                      ),
                    ),
                  ),
                  // ---------------------------------------

                  const SizedBox(height: 30),
                  SizedBox(
                    width: 200, height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.white,
                        foregroundColor: const Color(0xFF193155),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        elevation: 4,
                      ),
                      onPressed: _isLoading ? null : _loginWithNid,
                      child: _isLoading
                          ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(color: Color(0xFF193155), strokeWidth: 3))
                          : const Text('Sign in', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: 200, height: 45,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF193155),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: () => Navigator.pushReplacementNamed(context, 'register'),
                      child: const Text('Sign up', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}