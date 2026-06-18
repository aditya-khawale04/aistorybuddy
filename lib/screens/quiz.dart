import 'package:flutter/material.dart';
import 'package:aistorybuddy/utils/primarybutton.dart';
import 'package:aistorybuddy/data/quizmodel.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

class QuizePage extends StatefulWidget {
  const QuizePage({super.key});

  @override
  State<QuizePage> createState() => _QuizePageState();
}

class _QuizePageState extends State<QuizePage> {
  String _selectedValue = "";
  List<Quiz> _quiz = [];
  int _curerntIndexOfQuestion = 0;
  bool _isLoading = true;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _loadQuiz();
  }

  void nextQuestion() {
    setState(() {
      if (_curerntIndexOfQuestion < _quiz.length - 1) {
        _curerntIndexOfQuestion++;
        _selectedValue = ""; // Reset selection for the next question
      }
    });
  }

  void previousQuestion() {
    setState(() {
      if (_curerntIndexOfQuestion > 0) {
        _curerntIndexOfQuestion--;
        _selectedValue = ""; // Reset selection for the previous question
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text("Quiz Time!"),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _quiz.isEmpty
          ? const Center(child: Text("There are no questions"))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // The Question Text
                  Text(
                    _quiz[_curerntIndexOfQuestion].question,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Automatically generate RadioListTiles inside a modern RadioGroup
                  Expanded(
                    child: RadioGroup<String>(
                      groupValue: _selectedValue,
                      onChanged: (String? value) {
                        if (value != null) {
                          setState(() {
                            _selectedValue = value;
                          });
                        }
                      },
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: _quiz[_curerntIndexOfQuestion].options.map((
                          optionText,
                        ) {
                          return RadioListTile<String>(
                            title: Text(optionText),
                            value: optionText,
                            // No groupValue or onChanged needed here anymore!
                          );
                        }).toList(),
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // Check Answer Button
                  PrimaryButton(
                    title: "Check My Answer",
                    onPressed: () {
                      if (_selectedValue.isEmpty) {
                        // Optionally show a snackbar telling user to select an answer first
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Please select an answer first!'),
                          ),
                        );
                        return;
                      }
                      setState(() {
                        _isCorrect =
                            _selectedValue ==
                            _quiz[_curerntIndexOfQuestion].answer;
                      });
                      _isCorrect
                          ? ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Correct!')),
                            )
                          : ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Incorrect!')),
                            );
                    },
                  ),

                  const SizedBox(height: 30),

                  // Navigation Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      IconButton.filled(
                        onPressed: _curerntIndexOfQuestion > 0
                            ? previousQuestion
                            : null,
                        icon: const Icon(Icons.arrow_back_outlined),
                        iconSize: 32,
                      ),
                      Text(
                        "${_curerntIndexOfQuestion + 1} / ${_quiz.length}",
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      IconButton.filled(
                        onPressed: _curerntIndexOfQuestion < _quiz.length - 1
                            ? nextQuestion
                            : null,
                        icon: const Icon(Icons.arrow_forward_outlined),
                        iconSize: 32,
                      ),
                    ],
                  ),
                  const SizedBox(height: 50),
                ],
              ),
            ),
    );
  }

  Future<void> _loadQuiz() async {
    try {
      final quiz = await QuizRepository().loadLocalQuiz();
      if (mounted) {
        // Always check if mounted after an await!
        setState(() {
          _quiz = quiz;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
      debugPrint("Error loading quiz: $e");
    }
  }
}

class QuizRepository {
  Future<List<Quiz>> loadLocalQuiz() async {
    final String response = await rootBundle.loadString(
      'assets/data/quiz.json',
    );
    final List<dynamic> data = jsonDecode(response);
    return data.map((json) => Quiz.fromJson(json)).toList();
  }
}
