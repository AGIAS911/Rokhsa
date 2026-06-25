import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'package:my_project_new/forgetPassword/secondReset.dart';
import 'dart:math';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  bool _loading = true;
  String? nationalID;
  String? _generatedOtp;
  String? _currentRegisteredEmail;

  final String _senderEmail = "dansoud999999999@gmail.com"; 
  final String _senderAppPassword = "imax tdpl ezyp pbhv"; 

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    try {
      final uid = FirebaseAuth.instance.currentUser!.uid;
      DocumentSnapshot userDoc = await FirebaseFirestore.instance.collection("Users").doc(uid).get();
      
      if (userDoc.exists) {
        nationalID = userDoc["Nid"];
        _currentRegisteredEmail = userDoc["email"]; 
        DocumentSnapshot nationalDoc = await FirebaseFirestore.instance.collection("NIDs").doc(nationalID!).get();
        
        if (mounted) {
          setState(() {
            _nameController.text = nationalDoc["fullName"] ?? "No Name Found";
            _emailController.text = userDoc["email"] ?? "";
            _phoneController.text = userDoc["phoneNum"] ?? "";
            _loading = false;
          });
        }
      }
    } catch (e) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<bool> _sendRealEmail(String recipientEmail, String otpCode) async {
    try {
      final cleanPassword = _senderAppPassword.replaceAll(' ', '');
      final smtpServer = SmtpServer('smtp.gmail.com',
          port: 465,
          ssl: true,
          username: _senderEmail,
          password: cleanPassword);

      final message = Message()
        ..from = Address(_senderEmail, 'DVLD Support')
        ..recipients.add(recipientEmail)
        ..subject = 'Verification Code: $otpCode'
        ..html = """
          <div style="font-family: Arial, sans-serif; padding: 25px; border: 1px solid #e0e0e0; border-radius: 15px; max-width: 500px;">
            <h2 style="color: #193155; text-align: center;">Security Verification</h2>
            <p>Your verification code is:</p>
            <div style="background-color: #f4f6f9; padding: 20px; text-align: center; border-radius: 10px; margin: 20px 0;">
              <span style="color: #2196F3; font-size: 35px; font-weight: bold; letter-spacing: 8px;">$otpCode</span>
            </div>
            <p style="color: #666; font-size: 14px; text-align: center;">Do not share this code with anyone.</p>
          </div>
        """;

      await send(message, smtpServer).timeout(const Duration(seconds: 20));
      return true;
    } catch (e) {
      return false;
    }
  }

  void _startVerification(String title, TextEditingController controller, String fieldKey) async {
    if (controller.text.trim().isEmpty) return;

    setState(() => _loading = true);
    String otp = (Random().nextInt(9000) + 1000).toString();
    _generatedOtp = otp;
    
    String targetEmail = (fieldKey == 'email') ? controller.text.trim() : _currentRegisteredEmail!;
    bool isSent = await _sendRealEmail(targetEmail, otp);
    
    if (mounted) {
      setState(() => _loading = false);
      if (isSent) {
        _showOtpSheet(targetEmail, title, controller, fieldKey);
      } else {
        _showSnackBar("Failed to send email. Check connection.", Colors.red);
      }
    }
  }

  Future<void> _updateFirebaseData(String field, String newValue) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        if (field == 'email') {
          await user.verifyBeforeUpdateEmail(newValue);
          _showSnackBar("Verification link sent to new email", Colors.orange);
        }
        await FirebaseFirestore.instance.collection("Users").doc(user.uid).update({
          field: newValue,
        });
        if (mounted) {
          _showSnackBar("Profile updated successfully!", Colors.green);
          setState(() { if (field == 'email') _currentRegisteredEmail = newValue; });
        }
      }
    } on FirebaseAuthException catch (e) {
      _showSnackBar(e.message ?? "Update failed", Colors.red);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message), backgroundColor: color));
  }

  void _showOtpSheet(String email, String title, TextEditingController controller, String fieldKey) {
    final TextEditingController otpInputController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 25, right: 25, top: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.mark_email_read_rounded, size: 70, color: Color(0xFF193155)),
            const SizedBox(height: 15),
            const Text("OTP Verification", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            Text("Enter code sent to: $email", textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 30),
            TextField(
              controller: otpInputController,
              keyboardType: TextInputType.number,
              maxLength: 4,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, letterSpacing: 20),
              decoration: InputDecoration(hintText: "0000", counterText: "", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.green, minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () async {
                if (otpInputController.text == _generatedOtp) {
                  await _updateFirebaseData(fieldKey, controller.text);
                  if (mounted) { Navigator.pop(context); Navigator.pop(context); }
                } else {
                  _showSnackBar("Incorrect code", Colors.red);
                }
              },
              child: const Text("Verify Now", style: TextStyle(color: Colors.white, fontSize: 18)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  void _showEditSheet(String title, TextEditingController controller, String fieldKey) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
      builder: (context) => Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom, left: 25, right: 25, top: 25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text("Edit $title", style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),
            TextField(
              controller: controller,
              decoration: InputDecoration(labelText: "New $title", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)), prefixIcon: Icon(fieldKey == 'email' ? Icons.email : Icons.phone)),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF193155), minimumSize: const Size(double.infinity, 60), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () { _startVerification(title, controller, fieldKey); },
              child: const Text("Confirm & Send Code", style: TextStyle(color: Colors.white, fontSize: 16)),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Scaffold(body: Center(child: CircularProgressIndicator(color: Color(0xFF193155))));
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: double.infinity, padding: const EdgeInsets.only(top: 70, bottom: 50),
              decoration: const BoxDecoration(color: Color(0xFF193155), borderRadius: BorderRadius.vertical(bottom: Radius.circular(50))),
              child: Column(
                children: [
                  const CircleAvatar(radius: 55, backgroundColor: Colors.white, child: Icon(Icons.person, size: 65, color: Color(0xFF193155))),
                  const SizedBox(height: 20),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Text(_nameController.text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                children: [
                  _infoCard(Icons.badge, "National ID", nationalID ?? "N/A", null),
                  _infoCard(Icons.phone_android, "Phone Number", _phoneController.text, () => _showEditSheet("Phone Number", _phoneController, "phoneNum")),
                  _infoCard(Icons.email_outlined, "Email Address", _emailController.text, () => _showEditSheet("Email Address", _emailController, "email")),
                  const SizedBox(height: 30),
                  
                  _actionButton(Icons.lock_outline, "Change Password", Colors.blue.shade900, () async {
                    String otp = (Random().nextInt(9000) + 1000).toString();
                    setState(() => _loading = true);
                    bool isSent = await _sendRealEmail(_currentRegisteredEmail!, otp);
                    setState(() => _loading = false);

                    if (isSent && mounted) {
                      Navigator.push(context, MaterialPageRoute(builder: (context) => SecondReset(
                        title1: 'Verify identity', 
                        title2: 'Reset password',
                        correctOtp: otp,
                        userEmail: _currentRegisteredEmail!,
                      )));
                    } else {
                      _showSnackBar("Failed to send verification code", Colors.red);
                    }
                  }),

                  const SizedBox(height: 15),
                  _actionButton(Icons.logout_rounded, "Logout Account", Colors.red.shade800, () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
                  }),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoCard(IconData icon, String label, String value, VoidCallback? onEdit) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15), padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4))]),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF193155)),
          const SizedBox(width: 20),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)), Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold))])),
          if (onEdit != null) IconButton(icon: const Icon(Icons.edit_square, color: Colors.blueAccent), onPressed: onEdit),
        ],
      ),
    );
  }

  Widget _actionButton(IconData icon, String title, Color color, VoidCallback onTap) {
    return SizedBox(width: double.infinity, height: 60, child: ElevatedButton.icon(onPressed: onTap, icon: Icon(icon, color: Colors.white), label: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)), style: ElevatedButton.styleFrom(backgroundColor: color, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)), elevation: 0)));
  }
}