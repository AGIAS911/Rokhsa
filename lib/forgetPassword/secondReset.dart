import 'package:flutter/material.dart';
import 'thirdReset.dart';

class SecondReset extends StatelessWidget {
  final GlobalKey<FormState> myKey = GlobalKey<FormState>();
  final TextEditingController _codeController = TextEditingController();
  
  final String title1;
  final String title2;
  final String correctOtp; // الكود الصحيح
  final String userEmail;  // إيميل المستخدم

  SecondReset({
    super.key, 
    required this.title1, 
    required this.title2, 
    required this.correctOtp, 
    required this.userEmail
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title1, style: const TextStyle(color: Colors.white)), backgroundColor: const Color(0xFF193155), iconTheme: const IconThemeData(color: Colors.white)),
      body: Container(
        width: double.infinity, height: double.infinity,
        decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)])),
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
          child: Form(
            key: myKey,
            child: Column(
              children: [
                Text('We sent a verification code to:\n$userEmail', 
                  textAlign: TextAlign.center, style: const TextStyle(fontSize: 18.0, color: Colors.white)),
                const SizedBox(height: 40),
                _buildCodeField(),
                const SizedBox(height: 50),
                _buildVerifyButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCodeField() => TextFormField(
    controller: _codeController, maxLength: 4, keyboardType: TextInputType.number, textAlign: TextAlign.center,
    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 10, color: Color(0xFF193155)),
    decoration: InputDecoration(filled: true, fillColor: Colors.white.withOpacity(0.9), hintText: "0000", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none), counterText: ""),
  );

  Widget _buildVerifyButton(BuildContext context) => SizedBox(
    width: double.infinity, height: 55,
    child: ElevatedButton(
      onPressed: () {
        if (_codeController.text.trim() == correctOtp) {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (context) => ThirdReset(titles: title2, userEmail: userEmail))
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Invalid code, please check your email.'), backgroundColor: Colors.red));
        }
      },
      style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF193155), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
      child: const Text('Verify Code', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    ),
  );
}