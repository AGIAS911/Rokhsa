import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ThirdReset extends StatefulWidget {
  final String? titles;
  final String? userEmail; // الإيميل الممرر من الصفحات السابقة

  const ThirdReset({super.key, required this.titles, required this.userEmail});

  @override
  State<ThirdReset> createState() => _ThirdResetState();
}

class _ThirdResetState extends State<ThirdReset> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmPasswordController = TextEditingController();

  bool _isLoading = false;
  bool _isNewPasswordVisible = false;
  bool _isConfirmPasswordVisible = false;

  // الدالة الأساسية لتحديث كلمة المرور في Firestore
  Future<void> _handlePasswordReset() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 1. تنظيف الإيميل لضمان دقة البحث في Firestore
      String searchEmail = widget.userEmail!.trim();

      // 2. البحث عن الدوكيومنت الخاص بالمستخدم بناءً على الإيميل (كما في صورتك)
      var userQuery = await FirebaseFirestore.instance
          .collection("Users")
          .where("email", isEqualTo: searchEmail)
          .limit(1)
          .get();

      if (userQuery.docs.isNotEmpty) {
        // 3. الحصول على معرف الدوكيومنت (Document ID) لتنفيذ تحديث مباشر ومضمون
        String docId = userQuery.docs.first.id;
        String newPass = _newPasswordController.text.trim();

        // 4. تحديث حقل 'password' النصي في Firestore
        await FirebaseFirestore.instance
            .collection("Users")
            .doc(docId)
            .update({
          'password': newPass, // سيتم استبدال القيمة القديمة بالقيمة الجديدة هنا
        });

        // 5. محاولة مزامنة التغيير مع Firebase Auth (اختياري)
        try {
          final currentUser = FirebaseAuth.instance.currentUser;
          if (currentUser != null && currentUser.email == searchEmail) {
            await currentUser.updatePassword(newPass);
          }
        } catch (e) {
          debugPrint("Auth update skipped: User session not active.");
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Password updated successfully in database!'),
              backgroundColor: Colors.green,
            ),
          );
          // العودة لصفحة تسجيل الدخول
          Navigator.pushNamedAndRemoveUntil(context, 'login', (route) => false);
        }
      } else {
        _showError("User not found: Make sure the email is registered.");
      }
    } catch (e) {
      _showError("Update failed: ${e.toString()}");
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  void dispose() {
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.titles ?? "New Password", style: const TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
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
        child: _isLoading
            ? const Center(child: CircularProgressIndicator(color: Colors.white))
            : SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 40),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      const Text(
                        'Create a new password for your account.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 18.0, color: Colors.white),
                      ),
                      const SizedBox(height: 40),
                      
                      // حقل كلمة المرور الجديدة
                      _buildPasswordField(
                        controller: _newPasswordController,
                        label: 'New Password',
                        isVisible: _isNewPasswordVisible,
                        onToggle: (v) => setState(() => _isNewPasswordVisible = v),
                        validator: (value) {
                          if (value == null || value.isEmpty) return 'Please enter password';
                          if (value.length < 8) return 'Minimum 8 characters';
                          if (!RegExp(r'(?=.*[A-Z])').hasMatch(value)) return '1 Uppercase letter required';
                          if (!RegExp(r'(?=.*\d)').hasMatch(value)) return '1 Number required';
                          if (!RegExp(r'(?=.*[@$!%*?&])').hasMatch(value)) return '1 Special character required';
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 20),

                      // حقل تأكيد كلمة المرور
                      _buildPasswordField(
                        controller: _confirmPasswordController,
                        label: 'Confirm Password',
                        isVisible: _isConfirmPasswordVisible,
                        onToggle: (v) => setState(() => _isConfirmPasswordVisible = v),
                        validator: (value) {
                          if (value != _newPasswordController.text) return 'Passwords do not match';
                          return null;
                        },
                      ),
                      
                      const SizedBox(height: 50),

                      SizedBox(
                        width: double.infinity,
                        height: 60,
                        child: ElevatedButton(
                          onPressed: _handlePasswordReset,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF193155),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            elevation: 5,
                          ),
                          child: const Text(
                            'Update Password',
                            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  Widget _buildPasswordField({
    required TextEditingController controller,
    required String label,
    required bool isVisible,
    required ValueChanged<bool> onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !isVisible,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      style: const TextStyle(color: Color(0xFF193155), fontWeight: FontWeight.bold),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        prefixIcon: const Icon(Icons.lock_outline, color: Color(0xFF193155)),
        suffixIcon: IconButton(
          icon: Icon(isVisible ? Icons.visibility : Icons.visibility_off, color: const Color(0xFF193155)),
          onPressed: () => onToggle(!isVisible),
        ),
        hintText: label,
        errorStyle: const TextStyle(color: Colors.yellowAccent, fontWeight: FontWeight.bold),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
      validator: validator,
    );
  }
}