import 'dart:convert';
import 'package:aistorybuddy/data/quizmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:aistorybuddy/data//storymodel.dart';
import 'package:aistorybuddy/utils/storycard.dart';
import 'package:aistorybuddy/screens/quiz.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FlutterTts _flutterTts = FlutterTts();
  Map<String, String>? _currentVoice;
  bool isPlaying = false;

  // --- New State Variables ---
  List<Story> _stories = [];
  int _currentIndex = 0;
  bool _isLoading = true;

  List<Quiz> _quiz = [];

  @override
  void initState() {
    super.initState();
    _loadStories();
    _loadQuiz();
    initTTS();
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  // Fetch stories and save them to the _stories list
  Future<void> _loadStories() async {
    final stories = await StoryRepository().loadLocalStories();
    if (mounted) {
      setState(() {
        _stories = stories;
        _isLoading = false;
      });
    }
  }

  Future<void> _loadQuiz() async {
    final quiz = await QuizRepository().loadLocalQuiz();
    // if (mounted) {
    print(quiz);
      setState(() {
        _quiz = quiz;
      });
    // }
  }


  Future<void> initTTS() async {
    try {
      final data = await _flutterTts.getVoices;
      if (data != null) {
        List<Map> voices = List<Map>.from(data);
        var enVoices = voices
            .where(
              (voice) =>
                  voice['name'] != null &&
                  voice['name'].toString().toLowerCase().contains('en'),
            )
            .toList();

        if (enVoices.isNotEmpty) {
          setState(() {
            _currentVoice = Map<String, String>.from(enVoices.first);
          });
          setTTSVoice(_currentVoice!);
        }
      }
    } catch (error) {
      debugPrint("Error fetching voices: $error");
    }

    _flutterTts.setCompletionHandler(() {
      if (mounted) {
        setState(() {
          isPlaying = false;
        });
      }
    });
  }

  void setTTSVoice(Map<String, String> voice) {
    _flutterTts.setVoice({'name': voice['name']!, 'locale': voice['locale']!});
  }

  Future<void> speak(String text) async {
    await _flutterTts.speak(text);
    if (mounted) {
      setState(() {
        isPlaying = true;
      });
    }
  }

  Future<void> stop() async {
    await _flutterTts.stop();
    if (mounted) {
      setState(() {
        isPlaying = false;
      });
    }
  }

  Future<void> pause() async {
    await _flutterTts.pause();
    if (mounted) {
      setState(() {
        isPlaying = false;
      });
    }
  }

  void toggleButton(String text) {
    if (isPlaying) {
      pause();
    } else {
      speak(text);
    }
  }

  // --- Navigation Logic ---
  void _nextStory() {
    if (_currentIndex < _stories.length - 1) {
      stop(); // Stop reading the old story
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      stop(); // Stop reading the old story
      setState(() {
        _currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
          style: TextStyle(color: Theme.of(context).colorScheme.primary),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stories.isEmpty
          ? const Center(child: Text("No stories found"))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Container(
                    height: 200,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.secondary,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    child: Image.asset(
                      _stories[_currentIndex].coverImage,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 8.0,
                    ),
                    child: SingleChildScrollView(
                      child: Storycard(
                        title: _stories[_currentIndex].title,
                        content: _stories[_currentIndex].content,
                        image: _stories[_currentIndex].coverImage,
                      ),
                    ),
                  ),
                ),

                // Play/Pause Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20.0),
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      minimumSize: const Size(double.infinity, 50),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 25.0,
                        vertical: 20,
                      ),
                    ),
                    onPressed: () {
                      // Grab the content of the currently visible story
                      final currentStoryText = _stories[_currentIndex].content;
                      toggleButton(currentStoryText);
                    },
                    label: Text(
                      isPlaying ? "Pause reading" : "Read me a story",
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontSize: 30,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    icon: Icon(
                      isPlaying ? Icons.pause : Icons.music_note,
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Navigation Controls
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    IconButton.filled(
                      onPressed: _currentIndex > 0
                          ? _previousStory
                          : null, // Disables button if on first story
                      icon: const Icon(Icons.arrow_back_outlined),
                      iconSize: 32,
                    ),

                    // Optional: Show a counter (e.g., "1 / 5")
                    Text(
                      "${_currentIndex + 1} / ${_stories.length}",
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    IconButton.filled(
                      onPressed: _currentIndex < _stories.length - 1
                          ? _nextStory
                          : null, // Disables button if on last story
                      icon: const Icon(Icons.arrow_forward_outlined),
                      iconSize: 32,
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                FloatingActionButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const QuizePage()),
                    );

                  },
                  child: Text("Quiz Time!"),
                ),
              ],
            ),
    );
  }
}

class StoryRepository {
  Future<List<Story>> loadLocalStories() async {
    // Load the JSON string from the asset bundle
    final String response = await rootBundle.loadString(
      'assets/data/stories.json',
    );
    final List<dynamic> data = jsonDecode(response);
    // Map the raw JSON list to a list of Story objects
    return data.map((json) => Story.fromJson(json)).toList();
  }
}

class QuizRepository {
  Future<List<Quiz>> loadLocalQuiz() async {
    // Load the JSON string from the asset bundle
    final String response = await rootBundle.loadString(
      'assets/data/quiz.json',
    );
    final List<dynamic> data = jsonDecode(response);
    // Map the raw JSON list to a list of Story objects
    return data.map((json) => Quiz.fromJson(json)).toList();
  }
}
