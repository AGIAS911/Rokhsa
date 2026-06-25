import 'package:flutter/material.dart';

class TrafficRulesPage extends StatelessWidget {
  const TrafficRulesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Traffic Rules', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _buildBackground(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _buildRuleSection(
              "Right of Way (Priorities)",
              "1. Priority for vehicles inside the roundabout.\n"
              "2. Priority for the main road over the side road.\n"
              "3. Priority for emergency vehicles (Ambulance, Fire, Police).",
              Icons.priority_high,
            ),
            _buildRuleSection(
              "Speed Regulations",
              "1. Inside residential areas: 40-60 km/h.\n"
              "2. Main highways: 80-110 km/h.\n"
              "3. Near schools and hospitals: 20-30 km/h.",
              Icons.speed,
            ),
            _buildRuleSection(
              "Overtaking Rules",
              "1. Always overtake from the left side.\n"
              "2. Do not overtake on bridges or in tunnels.\n"
              "3. Ensure the road is clear before starting to overtake.",
              Icons.double_arrow,
            ),
            _buildRuleSection(
              "Safety Requirements",
              "1. All passengers must wear seatbelts.\n"
              "2. Using mobile phones while driving is strictly prohibited.\n"
              "3. Children under 10 must sit in the back seat.",
              Icons.security,
            ),
          ],
        ),
      ),
    );
  }

  // ويدجت لبناء قسم القاعدة بشكل قابل للتوسع
  Widget _buildRuleSection(String title, String content, IconData icon) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white.withOpacity(0.9),
      child: ExpansionTile(
        leading: Icon(icon, color: const Color(0xFF193155)),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF193155)),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              content,
              style: const TextStyle(fontSize: 15, height: 1.5, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  // الخلفية المتدرجة الموحدة لتطبيقك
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