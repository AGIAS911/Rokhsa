import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class PracticalStudyPage extends StatefulWidget {
  const PracticalStudyPage({super.key});

  @override
  State<PracticalStudyPage> createState() => _PracticalStudyPageState();
}

class _PracticalStudyPageState extends State<PracticalStudyPage> {
  late YoutubePlayerController _controller;

  @override
  void initState() {
    super.initState();
  
    final videoId = YoutubePlayer.convertUrlToId("https://youtu.be/U3HLRhrN4aw?si=BDmSYhjcf7n2aZtT");
    
    _controller = YoutubePlayerController(
      initialVideoId: videoId!,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Practical Driving Tips', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBackground(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
            
              YoutubePlayer(
                controller: _controller,
                showVideoProgressIndicator: true,
                progressIndicatorColor: Colors.blueAccent,
              ),
              
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Essential Pre-Start Checklist",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 15),
                    
                   
                    _buildTipItem("Adjust Seat & Mirrors", "Ensure you can comfortably reach the pedals and have a clear view of the road behind you."),
                    _buildTipItem("Safety Belt", "Put on your seatbelt immediately and kindly ask the examiner to wear theirs as well."),
                    _buildTipItem("Neutral Gear", "Check that the car is in neutral (N) or park (P) before starting the engine."),
                    
                    const SizedBox(height: 25),
                    const Text(
                      "Key Practical Maneuvers",
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                    const SizedBox(height: 15),

                   
                    _buildInstructionCard("Parallel Parking", "Check your blind spots, use your indicators, and maintain a slow, steady speed."),
                    _buildInstructionCard("The Hill Start", "Balance the clutch and accelerator to prevent the car from rolling backward."),
                    _buildInstructionCard("Lane Changes", "Mirror, Signal, Maneuver. Always look over your shoulder before switching lanes."),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildTipItem(String title, String desc) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle, color: Colors.greenAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 16)),
                Text(desc, style: const TextStyle(color: Colors.white70, fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildInstructionCard(String title, String desc) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      color: Colors.white.withOpacity(0.9),
      child: ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF193155))),
        subtitle: Text(desc, style: const TextStyle(color: Colors.black87)),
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