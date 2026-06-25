import 'package:flutter/material.dart';

class MockExamPage extends StatefulWidget {
  const MockExamPage({super.key});

  @override
  State<MockExamPage> createState() => _MockExamPageState();
}

class _MockExamPageState extends State<MockExamPage> {
  int _currentQuestionIndex = 0;
  int? _selectedOptionIndex;
  bool _isAnswered = false;
  int _score = 0;

  final List<Map<String, dynamic>> _questions = [
    {
      "question": "What does this sign mean?",
      "image": "assets/signs/stop.png",
      "options": ["Yield", "No Entry", "Stop", "Parking"],
      "correctIndex": 2,
    },
    {
      "question": "Which vehicle has the priority in a roundabout?",
      "image": null, 
      "options": ["The vehicle entering", "The vehicle inside", "The faster vehicle", "The larger vehicle"],
      "correctIndex": 1,
    },
    {
      "question": "What is the speed limit in residential areas in Jordan?",
      "image": "assets/signs/speed-limit.png",
      "options": ["80 km/h", "100 km/h", "40-60 km/h", "20 km/h"],
      "correctIndex": 2,
    },
  ];

  void _handleOptionTap(int index) {
    if (_isAnswered) return;

    setState(() {
      _selectedOptionIndex = index;
      _isAnswered = true;
      if (index == _questions[_currentQuestionIndex]["correctIndex"]) {
        _score++;
      }
    });
  }

  void _nextQuestion() {
    setState(() {
      if (_currentQuestionIndex < _questions.length - 1) {
        _currentQuestionIndex++;
        _selectedOptionIndex = null;
        _isAnswered = false;
      } else {
        _showResultDialog();
      }
    });
  }

  void _showResultDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text("Exam Finished!"),
        content: Text("Your Score: $_score / ${_questions.length}"),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context); // إغلاق الحوار
              Navigator.pop(context); // العودة لصفحة الدراسة
            },
            child: const Text("Back to Study"),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _currentQuestionIndex = 0;
                _score = 0;
                _isAnswered = false;
                _selectedOptionIndex = null;
              });
            },
            child: const Text("Restart"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final questionData = _questions[_currentQuestionIndex];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mock Exam', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF193155),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _buildBackground(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
             
              LinearProgressIndicator(
                value: (_currentQuestionIndex + 1) / _questions.length,
                backgroundColor: Colors.white24,
                color: Colors.greenAccent,
              ),
              const SizedBox(height: 20),
              
         
              Card(
                color: Colors.white.withOpacity(0.9),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      Text(
                        "Question ${_currentQuestionIndex + 1}",
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        questionData["question"],
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      if (questionData["image"] != null) ...[
                        const SizedBox(height: 15),
                        Image.asset(questionData["image"], height: 100),
                      ]
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

          
              Expanded(
                child: ListView.builder(
                  itemCount: questionData["options"].length,
                  itemBuilder: (context, index) {
                    Color itemColor = Colors.white;
                    if (_isAnswered) {
                      if (index == questionData["correctIndex"]) {
                        itemColor = Colors.green.shade300;
                      } else if (index == _selectedOptionIndex) {
                        itemColor = Colors.red.shade300;
                      }
                    }

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: InkWell(
                        onTap: () => _handleOptionTap(index),
                        child: Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: itemColor.withOpacity(0.9),
                            borderRadius: BorderRadius.circular(15),
                            border: Border.all(
                              color: _selectedOptionIndex == index ? const Color(0xFF193155) : Colors.transparent,
                              width: 2,
                            ),
                          ),
                          child: Text(
                            questionData["options"][index],
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

        
              if (_isAnswered)
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF193155),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  onPressed: _nextQuestion,
                  child: Text(
                    _currentQuestionIndex < _questions.length - 1 ? "Next Question" : "Finish Exam",
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
            ],
          ),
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