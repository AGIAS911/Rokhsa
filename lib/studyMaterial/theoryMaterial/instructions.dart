import 'package:flutter/material.dart';

class InstructionsPage extends StatelessWidget {
  const InstructionsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Exam Instructions', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _buildBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "Follow these instructions to ensure a smooth exam day experience in Jordan.",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),
            
            
            _buildInstructionCard(
              "Required Documents",
              "• Your original Civil Status ID (Identity Card).\n"
              "• The payment receipt for the exam fees.\n"
              "• The training certificate from your driving school.",
              Icons.assignment_ind,
              Colors.orange,
            ),

           
            _buildInstructionCard(
              "Theoretical Exam Tips",
              "• Arrive 30 minutes before your scheduled time.\n"
              "• Read each question carefully; you have enough time.\n"
              "• Ensure you answer all 40 questions; the passing score is 36/40.",
              Icons.computer,
              Colors.blue,
            ),

          

            _buildInstructionCard(
              "After Passing",
              "• Head to the licensing office to issue your license.\n"
              "• Bring a personal photo (usually 4x6 with white background).\n"
              "• Keep your temporary permit until the plastic card is ready.",
              Icons.card_membership,
              Colors.purple,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionCard(String title, String content, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 20),
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white.withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: color.withOpacity(0.1),
                  child: Icon(icon, color: color),
                ),
                const SizedBox(width: 15),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF193155),
                  ),
                ),
              ],
            ),
            const Divider(height: 30),
            Text(
              content,
              style: const TextStyle(
                fontSize: 15,
                height: 1.6,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget _buildBackground({required Widget child}) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFF193155),
            Color(0xFF818692),
            Color(0xFFB7C1CA),
          ],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}