import 'package:flutter/material.dart';
import 'package:aistorybuddy/data/quizmodel.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'package:confetti/confetti.dart';
import 'package:audioplayers/audioplayers.dart';

class QuizePage extends StatefulWidget {
  const QuizePage({super.key});

  @override
  State<QuizePage> createState() => _QuizePageState();
}

class _QuizePageState extends State<QuizePage>
    with SingleTickerProviderStateMixin {
  final player = AudioPlayer();
  final AudioCache audioCache = AudioCache();
  String _selectedValue = "";
  List<Quiz> _quiz = [];
  int _curerntIndexOfQuestion = 0;
  bool _isLoading = true;

  // State variables for animations
  bool _isCorrect = false;
  bool _hasCheckedAnswer = false;

  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _loadQuiz();

    audioCache.load("assets/audio/celebration.mp3");
    _confettiController = ConfettiController(
      duration: const Duration(seconds: 2),
    );

    // Setup Shake Animation
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    _shakeAnimation =
        TweenSequence<double>([
          TweenSequenceItem(tween: Tween(begin: 0.0, end: 10.0), weight: 1),
          TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
          TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
          TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
        ]).animate(
          CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
        );
  }

  @override
  void dispose() {
    _confettiController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void nextQuestion() {
    setState(() {
      if (_curerntIndexOfQuestion < _quiz.length - 1) {
        _curerntIndexOfQuestion++;
        _selectedValue = "";
        _hasCheckedAnswer = false;
      }
    });
  }

  void previousQuestion() {
    setState(() {
      if (_curerntIndexOfQuestion > 0) {
        _curerntIndexOfQuestion--;
        _selectedValue = "";
        _hasCheckedAnswer = false;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.primary,
        title: const Text("Quiz Time!"),
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: SafeArea(
        child: Stack(
          children: [
            // Main Content
            Positioned.fill(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _quiz.isEmpty
                  ? Center(
                      child: Text(
                        "There are no questions",
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20.0,
                        vertical: 16.0,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Question Text
                          Text(
                            _quiz[_curerntIndexOfQuestion].question,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 24),

                          // Options
                          Expanded(
                            child: SingleChildScrollView(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: _quiz[_curerntIndexOfQuestion].options
                                    .map((optionText) {
                                      final isSelected =
                                          _selectedValue == optionText;

                                      Color borderColor = Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant;
                                      Color textColor = Theme.of(
                                        context,
                                      ).colorScheme.onSurface;
                                      Color backgroundColor = Theme.of(
                                        context,
                                      ).colorScheme.surfaceContainerLowest;

                                      if (isSelected) {
                                        if (!_hasCheckedAnswer) {
                                          borderColor = Theme.of(
                                            context,
                                          ).colorScheme.primary;
                                          textColor = Theme.of(
                                            context,
                                          ).colorScheme.primary;
                                        } else {
                                          if (_isCorrect) {
                                            borderColor = Theme.of(
                                              context,
                                            ).colorScheme.tertiary;
                                            textColor = Theme.of(
                                              context,
                                            ).colorScheme.tertiary;
                                            backgroundColor = Theme.of(context)
                                                .colorScheme
                                                .tertiaryContainer
                                                .withValues(alpha: 0.2);
                                          } else {
                                            borderColor = Theme.of(
                                              context,
                                            ).colorScheme.error;
                                            textColor = Theme.of(
                                              context,
                                            ).colorScheme.error;
                                            backgroundColor = Theme.of(context)
                                                .colorScheme
                                                .errorContainer
                                                .withValues(alpha: 0.2);
                                          }
                                        }
                                      }

                                      return Padding(
                                        padding: const EdgeInsets.only(
                                          bottom: 12.0,
                                        ),
                                        child: AnimatedContainer(
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeInOutCubic,
                                          decoration: BoxDecoration(
                                            color: backgroundColor,
                                            borderRadius: BorderRadius.circular(
                                              32,
                                            ),
                                            border: Border.all(
                                              color: borderColor,
                                              width: isSelected ? 2 : 1,
                                            ),
                                          ),
                                          child: RadioListTile<String>(
                                            title: Text(
                                              optionText,
                                              style: Theme.of(context)
                                                  .textTheme
                                                  .labelLarge
                                                  ?.copyWith(color: textColor),
                                            ),
                                            value: optionText,
                                            groupValue: _selectedValue,
                                            onChanged: (String? value) {
                                              if (value != null) {
                                                setState(() {
                                                  _selectedValue = value;
                                                  _hasCheckedAnswer =
                                                      false; // Reset checking state if they change answer
                                                });
                                              }
                                            },
                                            activeColor: textColor,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(32),
                                            ),
                                            contentPadding:
                                                const EdgeInsets.symmetric(
                                                  horizontal: 16,
                                                  vertical: 4,
                                                ),
                                          ),
                                        ),
                                      );
                                    })
                                    .toList(),
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          // Check Answer Button with Shake Animation
                          AnimatedBuilder(
                            animation: _shakeAnimation,
                            builder: (context, child) {
                              return Transform.translate(
                                offset: Offset(_shakeAnimation.value, 0),
                                child: child,
                              );
                            },
                            child: ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Theme.of(
                                  context,
                                ).colorScheme.primary,
                                foregroundColor: Theme.of(
                                  context,
                                ).colorScheme.onPrimary,
                                minimumSize: const Size(double.infinity, 56),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                elevation: 0,
                              ),
                              onPressed: () async {
                                if (_selectedValue.isEmpty) {
                                  _shakeController.forward(from: 0.0);
                                  return;
                                }

                                final isCorrect =
                                    _selectedValue ==
                                    _quiz[_curerntIndexOfQuestion].answer;

                                setState(() {
                                  _isCorrect = isCorrect;
                                  _hasCheckedAnswer = true;
                                });

                                if (isCorrect) {
                                  await player.play(AssetSource('audio/celebration.mp3'));
                                  _confettiController.play();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Correct! ',
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onTertiary,
                                        ),
                                      ),
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.tertiary,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                } else {
                                  await player.play(AssetSource('audio/error.mp3'));
                                  _shakeController.forward(from: 0.0);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'Incorrect, try again!',
                                        style: TextStyle(
                                          color: Theme.of(
                                            context,
                                          ).colorScheme.onError,
                                        ),
                                      ),
                                      backgroundColor: Theme.of(
                                        context,
                                      ).colorScheme.error,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                }
                              },
                              child: Text(
                                "Check My Answer",
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onPrimary,
                                    ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // Navigation Buttons
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                            children: [
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                                onPressed: _curerntIndexOfQuestion > 0
                                    ? previousQuestion
                                    : null,
                                icon: const Icon(Icons.arrow_back_outlined),
                                iconSize: 24,
                              ),
                              Text(
                                "${_curerntIndexOfQuestion + 1} / ${_quiz.length}",
                                style: Theme.of(context).textTheme.labelLarge
                                    ?.copyWith(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.onSurface,
                                    ),
                              ),
                              IconButton.filled(
                                style: IconButton.styleFrom(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  foregroundColor: Theme.of(
                                    context,
                                  ).colorScheme.onPrimaryContainer,
                                ),
                                onPressed:
                                    _curerntIndexOfQuestion < _quiz.length - 1
                                    ? nextQuestion
                                    : null,
                                icon: const Icon(Icons.arrow_forward_outlined),
                                iconSize: 24,
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
            ),

            // Confetti Overlay
            Align(
              alignment: Alignment.topCenter,
              child: ConfettiWidget(
                confettiController: _confettiController,
                blastDirectionality: BlastDirectionality.explosive,
                shouldLoop: false,
                emissionFrequency: 0.05,
                numberOfParticles: 25,
                gravity: 0.2,
                colors: [
                  Theme.of(context).colorScheme.primary,
                  Theme.of(context).colorScheme.tertiary,
                  Theme.of(context).colorScheme.secondary,
                  Colors.amber,
                  Colors.blueAccent,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _loadQuiz() async {
    try {
      final quiz = await QuizRepository().loadLocalQuiz();
      if (mounted) {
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
