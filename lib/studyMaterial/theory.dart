import 'package:flutter/material.dart';
import 'package:my_project_new/studyMaterial/theoryMaterial/exam.dart';
import 'package:my_project_new/studyMaterial/theoryMaterial/instructions.dart';
import 'package:my_project_new/studyMaterial/theoryMaterial/rules.dart';
import 'package:my_project_new/studyMaterial/theoryMaterial/signs.dart';
// تأكد من استيراد ملفات الصفحات هنا
// import 'traffic_signs_page.dart'; 

class TheoryStudyPage extends StatelessWidget {
  const TheoryStudyPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Theory Study', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _buildBackground(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              const Text(
                "Prepare for your theoretical exam by studying signs and practicing mock tests.",
                style: TextStyle(color: Colors.white70, fontSize: 16),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Expanded(
                child: GridView.count(
                  crossAxisCount: 2,
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  children: [
                  _buildStudyCard(context, "Traffic Signs", Icons.warning_amber_rounded, Colors.orange, const TrafficSignsPage()),
                  _buildStudyCard(context, "Traffic Rules", Icons.menu_book_rounded, Colors.blue, const TrafficRulesPage()),
                  _buildStudyCard(context, "Mock Exams", Icons.quiz_rounded, Colors.green, const MockExamPage()),
                  _buildStudyCard(context, "Instructions", Icons.info_outline_rounded, Colors.purple, const InstructionsPage()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudyCard(BuildContext context, String title, IconData icon, Color iconColor, Widget destinationPage) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      color: Colors.white.withOpacity(0.95),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => destinationPage),
          );
        },
        borderRadius: BorderRadius.circular(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 45, color: iconColor),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF193155)),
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
          colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}