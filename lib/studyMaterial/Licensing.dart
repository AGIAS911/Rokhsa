import 'package:flutter/material.dart';

class CarLicensingTipsPage extends StatelessWidget {
  const CarLicensingTipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Car Licensing Tips', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBackground(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              "Important checklist before heading to the licensing center.",
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 25),

            // نصيحة تظليل الزجاج
            _buildTipCard(
              "Window Tinting",
              "Ensure all unauthorized window tinting is removed. All glass must be clear as per legal standards.",
              Icons.visibility,
              Colors.redAccent,
            ),

            // نصيحة الإضاءة والميكانيك
            _buildTipCard(
              "Lights & Mechanics",
              "Inspect all exterior lights (Headlights, Indicators, Brake lights). Check engine condition and ensure no fluid leaks.",
              Icons.build,
              Colors.blueAccent,
            ),

            // نصيحة الدخان والعادم
            _buildTipCard(
              "Exhaust Emissions",
              "Check for excessive exhaust smoke. Cars with heavy smoke will fail the environmental test.",
              Icons.cloud_off,
              Colors.grey,
            ),

            // نصيحة بدن السيارة والزجاج
            _buildTipCard(
              "Body & Glass Integrity",
              "Ensure the car body has no major damage. The windshield and windows must be free from cracks.",
              Icons.car_repair,
              Colors.orangeAccent,
            ),

            // نصيحة الملصقات والزينة
            _buildTipCard(
              "Stickers & Decorations",
              "Remove all stickers and unauthorized decorations from the body and glass. Car must look as per official records.",
              Icons.block,
              Colors.red,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTipCard(String title, String content, IconData icon, Color iconColor) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white.withOpacity(0.95),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: iconColor, size: 30),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Color(0xFF193155)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    content,
                    style: const TextStyle(fontSize: 14, color: Colors.black87, height: 1.4),
                  ),
                ],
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
          colors: [Color(0xFF193155), Color(0xFF818692), Color(0xFFB7C1CA)],
        ),
      ),
      child: SafeArea(child: child),
    );
  }
}