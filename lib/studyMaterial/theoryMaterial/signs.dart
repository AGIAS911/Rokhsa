import 'package:flutter/material.dart';

class TrafficSignsPage extends StatelessWidget {
  const TrafficSignsPage({super.key});

 
final List<Map<String, String>> signs = const [
  // المجموعات الجديدة بناءً على الصور المرسلة
  {
    "img": "assets/signs/bus.png",
    "title": "Bus Only Lane",
    "desc": "This lane is reserved exclusively for public buses. Driving other vehicles here is a violation."
  },
  {
    "img": "assets/signs/crossroad.png",
    "title": "Crossroad Ahead",
    "desc": "Warning of an intersection ahead. Be prepared to yield and follow right-of-way rules."
  },
  {
    "img": "assets/signs/forbiddenn.png",
    "title": "Forbidden (No Vehicles)",
    "desc": "Entry is prohibited for all types of motorized vehicles in both directions."
  },
  {
    "img": "assets/signs/forbidden.png",
    "title": "No Entry",
    "desc": "Entry is strictly prohibited from this side. Usually found on one-way streets."
  },
  {
    "img": "assets/signs/no-overtaking.png",
    "title": "No Overtaking",
    "desc": "Passing other vehicles is strictly prohibited due to limited visibility or road hazards."
  },
  {
    "img": "assets/signs/no-stopping.png",
    "title": "No Stopping",
    "desc": "Vehicles are not allowed to stop or park at any time in this designated zone."
  },
  {
    "img": "assets/signs/no-turn-right.png",
    "title": "No Right Turn",
    "desc": "Making a right turn at the next intersection is forbidden."
  },
  {
    "img": "assets/signs/parking.png",
    "title": "Parking Permitted",
    "desc": "This area is designated for parking vehicles. Check for specific time limits."
  },
  {
    "img": "assets/signs/sign.png",
    "title": "General Hazard",
    "desc": "Warning of a danger not covered by specific signs. Drive with extreme caution."
  },
  {
    "img": "assets/signs/slippery-sign.png",
    "title": "Slippery Road",
    "desc": "Warning that the road surface becomes very slippery when wet or icy."
  },
  {
    "img": "assets/signs/slope.png",
    "title": "Steep Hill (Descent)",
    "desc": "Warning of a steep downward slope ahead. Use lower gears to control speed."
  },
  {
    "img": "assets/signs/speed-limit.png",
    "title": "Speed Limit (50)",
    "desc": "The maximum speed allowed on this road is 50 km/h."
  },
  {
    "img": "assets/signs/stop.png",
    "title": "Stop",
    "desc": "You must come to a full stop and yield to all other traffic before proceeding."
  },
  {
    "img": "assets/signs/traffic-sign.png",
    "title": "Traffic Signals",
    "desc": "Warning of a signal-controlled intersection ahead. Prepare to stop."
  },
  {
    "img": "assets/signs/turn-right.png",
    "title": "Turn Right Ahead",
    "desc": "Warning of a sharp curve or mandatory turn to the right ahead."
  },
  {
    "img": "assets/signs/yield.png",
    "title": "Yield",
    "desc": "Give way to traffic on the main road before entering."
  },
  {
    "img": "assets/signs/zebra-crossing.png",
    "title": "Pedestrian Crossing",
    "desc": "A designated path for pedestrians to cross the road. Drivers must stop for them."
  },
];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Traffic Signs", style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: _buildBackground(
        child: GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3, 
            mainAxisSpacing: 12, 
            crossAxisSpacing: 12,
          ),
          itemCount: signs.length,
          itemBuilder: (context, index) {
            return GestureDetector(
              onTap: () => _showSignDetail(context, signs[index]),
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Image.asset(
                    signs[index]['img']!,
                    errorBuilder: (context, error, stackTrace) => const Icon(Icons.warning, color: Colors.orange),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _showSignDetail(BuildContext context, Map<String, String> sign) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              height: 100,
              width: 100,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Image.asset(
                sign['img']!,
                errorBuilder: (context, error, stackTrace) => const Icon(Icons.image_not_supported, size: 50),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              sign['title']!,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Color(0xFF193155)),
            ),
            const SizedBox(height: 12),
            Text(
              sign['desc']!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.black87),
            ),
            const SizedBox(height: 30),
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