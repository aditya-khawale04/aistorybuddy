import 'dart:convert';
import 'package:aistorybuddy/data/quizmodel.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:aistorybuddy/data/storymodel.dart';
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

  //  State Variables
  List<Story> _stories = [];
  int _currentIndex = 0;
  bool _isLoading = true;
  List<Quiz> _quiz = [];

  //  PageView Variables
  final PageController _pageController = PageController();
  double _progress = 0.5;

  @override
  void initState() {
    super.initState();
    _loadStories();
    _loadQuiz();
    initTTS();
  }

  @override
  void dispose() {
    _pageController.dispose();
    _flutterTts.stop();
    super.dispose();
  }

  void _onPageChanged(int index) {
    setState(() {
      _progress = index == 0 ? 0.5 : 1.0;
    });
    // Stop reading if swiped to quiz
    if (index == 1 && isPlaying) {
      stop();
    }
  }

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
    if (mounted) {
      setState(() {
        _quiz = quiz;
      });
    }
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

  void _nextStory() {
    if (_currentIndex < _stories.length - 1) {
      stop();
      setState(() {
        _currentIndex++;
      });
    }
  }

  void _previousStory() {
    if (_currentIndex > 0) {
      stop();
      setState(() {
        _currentIndex--;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          widget.title,
          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _stories.isEmpty
          ? Center(
              child: Text(
                "No stories found",
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: _onPageChanged,
                    physics: const BouncingScrollPhysics(),
                    children: [_buildStorySlide(), const QuizePage()],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 24.0,
                  ),
                  child: LinearProgressIndicator(
                    value: _progress,
                    backgroundColor: Theme.of(
                      context,
                    ).colorScheme.surfaceContainerHighest,
                    color: Theme.of(context)
                        .colorScheme
                        .tertiaryContainer, // Uses the green theme color
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(
                      16,
                    ), // rounded: DEFAULT (1rem)
                  ),
                ),
              ],
            ),
    );
  }

  Widget _buildStorySlide() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerLow,
              borderRadius: BorderRadius.circular(24), // rounded: md
              border: Border.all(
                color: Theme.of(context).colorScheme.outlineVariant,
                width: 1,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(23),
              child: Image.asset(
                _stories[_currentIndex].coverImage,
                fit: BoxFit.cover,
                alignment: Alignment.center,
              ),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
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
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              minimumSize: const Size(double.infinity, 60),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(9999),
              ),
              elevation: 0,
            ),
            onPressed: () {
              final currentStoryText = _stories[_currentIndex].content;
              toggleButton(currentStoryText);
            },
            label: Text(
              isPlaying ? "Pause reading" : "Read me a story",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onPrimary,
              ),
              textAlign: TextAlign.center,
            ),
            icon: Icon(
              isPlaying ? Icons.pause : Icons.volume_up,
              color: Theme.of(context).colorScheme.onPrimary,
              size: 24,
            ),
          ),
        ),
        const SizedBox(height: 24),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onPrimaryContainer,
              ),
              onPressed: _currentIndex > 0 ? _previousStory : null,
              icon: const Icon(Icons.arrow_back_outlined),
              iconSize: 24,
            ),
            Text(
              "${_currentIndex + 1} / ${_stories.length}",
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            IconButton.filled(
              style: IconButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                foregroundColor: Theme.of(
                  context,
                ).colorScheme.onPrimaryContainer,
              ),
              onPressed: _currentIndex < _stories.length - 1
                  ? _nextStory
                  : null,
              icon: const Icon(Icons.arrow_forward_outlined),
              iconSize: 24,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class StoryRepository {
  Future<List<Story>> loadLocalStories() async {
    final String response = await rootBundle.loadString(
      'assets/data/stories.json',
    );
    final List<dynamic> data = jsonDecode(response);
    return data.map((json) => Story.fromJson(json)).toList();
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
