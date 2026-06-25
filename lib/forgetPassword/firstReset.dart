import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:mailer/mailer.dart';
import 'package:mailer/smtp_server.dart';
import 'dart:math';
import 'secondReset.dart';

class FirstReset extends StatefulWidget {
  const FirstReset({super.key});

  @override
  State<FirstReset> createState() => _FirstResetState();
}

class _FirstResetState extends State<FirstReset> {
  final GlobalKey<FormState> myKey = GlobalKey<FormState>();
  final TextEditingController _nationalIdController = TextEditingController();
  bool _isSending = false;

  // إعدادات الإرسال (تأكد من وضع الـ App Password الصحيح)
  final String _senderEmail = "dansoud999999999@gmail.com";
  final String _senderAppPassword = "imax tdpl ezyp pbhv";

  Future<void> _handleFirstStep() async {
    if (!myKey.currentState!.validate()) return;

    setState(() => _isSending = true);
    String nid = _nationalIdController.text.trim();

    try {
      // 1. التأكد من وجود الرقم الوطني في كولكشن Users
      var userQuery = await FirebaseFirestore.instance
          .collection("Users")
          .where("Nid", isEqualTo: nid)
          .limit(1)
          .get();

      if (userQuery.docs.isEmpty) {
        _showSnackBar("This National ID is not registered!", Colors.red);
        setState(() => _isSending = false);
        return;
      }

      // 2. جلب الإيميل وتوليد الكود
      String userEmail = userQuery.docs.first.get("email");
      String generatedOtp = (Random().nextInt(9000) + 1000).toString();

      // 3. إرسال الإيميل الحقيقي (Port 465)
      final smtpServer = SmtpServer('smtp.gmail.com',
          port: 465,
          ssl: true,
          username: _senderEmail,
          password: _senderAppPassword.replaceAll(' ', ''));

      final message = Message()
        ..from = Address(_senderEmail, 'DVLD Security')
        ..recipients.add(userEmail)
        ..subject = 'Verification Code: $generatedOtp'
        ..html = "<h3>Your Reset Code is:</h3><h1>$generatedOtp</h1>";

      await send(message, smtpServer).timeout(const Duration(seconds: 20));

      if (mounted) {
        // الانتقال مع تمرير كافة المتغيرات المطلوبة
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => SecondReset(
              title1: 'Verify Email',
              title2: 'Set New Password',
              userEmail: userEmail,
              correctOtp: generatedOtp,
            ),
          ),
        );
      }
    } catch (e) {
      _showSnackBar("Connection error or invalid App Password.", Colors.red);
      debugPrint("Error: $e");
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _showSnackBar(String msg, Color color) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: color));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reset Password (1/3)', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBackground(
        child: _isSending 
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
              child: Form(
                key: myKey,
                child: Column(
                  children: [
                    const Text('Enter your National ID to receive a verification code.',
                      textAlign: TextAlign.center, style: TextStyle(fontSize: 18.0, color: Colors.white)),
                    const SizedBox(height: 40),
                    _buildTextField(
                      controller: _nationalIdController,
                      label: 'National ID',
                      icon: Icons.badge_outlined,
                      keyboardType: TextInputType.number,
                      maxLength: 10,
                      validator: (v) => (v == null || v.length != 10) ? 'Enter valid 10 digits' : null,
                    ),
                    const SizedBox(height: 50),
                    _buildButton(),
                  ],
                ),
              ),
            ),
      ),
    );
  }

  Widget _buildButton() => SizedBox(
    width: double.infinity, height: 55,
    child: ElevatedButton(
      onPressed: _handleFirstStep,
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF193155), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
      child: const Text('Send Code', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    ),
  );

  Widget _buildBackground({required Widget child}) => Container(
    width: double.infinity, height: double.infinity,
    decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)])),
    child: SafeArea(child: child),
  );

  Widget _buildTextField({required TextEditingController controller, required String label, required IconData icon, required int maxLength, String? Function(String?)? validator, TextInputType keyboardType = TextInputType.text}) {
    return TextFormField(
      controller: controller, maxLength: maxLength, keyboardType: keyboardType,
      decoration: InputDecoration(filled: true, fillColor: Colors.white.withOpacity(0.9), prefixIcon: Icon(icon, color: const Color(0xFF193155)), hintText: label, border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none), counterText: ""),
      validator: validator,
    );
  }
}