import 'package:flutter/material.dart';
import 'package:my_project_new/studyMaterial/Licensing.dart';
import 'package:my_project_new/studyMaterial/practical.dart';
import 'package:my_project_new/studyMaterial/theory.dart';

class Study extends StatelessWidget {
  const Study({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        StudyCard(
          title: "Theory Learning Materials",
          description:
              "Comprehensive content to help you understand traffic rules.",
          icon: Icons.menu_book,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const TheoryStudyPage()),
            );
          },
        ),

        const SizedBox(height: 16),

        StudyCard(
          title: "Practical Driving Tips",
          description:
              "Guidelines to help you pass the practical driving test.",
          icon: Icons.directions_car,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const PracticalStudyPage(),
              ),
            );
          },
        ),

        const SizedBox(height: 16),

        StudyCard(
          title: "Car Licensing Tips",
          description:
              "Everything you need to know before licensing your vehicle.",
          icon: Icons.fact_check,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const CarLicensingTipsPage(),
              ),
            );
          },
        ),
      ],
    );
  }
}

class StudyCard extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback onTap;

  const StudyCard({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.9),
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, size: 36, color: const Color.fromARGB(255, 25, 49, 85)),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color.fromARGB(255, 25, 49, 85),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
