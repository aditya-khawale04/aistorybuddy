import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  final FlutterTts _flutterTts = FlutterTts();
  Map _currentVoice = {};
  bool isPlaying = false;
  @override
  void initState() {
    super.initState();
    initTTS();
    getStories();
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
      body: Column(
        children: [
          Container(
            height: 250,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.secondary,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.white, width: 3),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              color: Theme.of(context).colorScheme.surface,
              elevation: 5,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    Row(
                      spacing: 2,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      mainAxisSize: MainAxisSize.max,
                      children: [
                        Text(
                          "Title",
                          style: Theme.of(context).textTheme.labelLarge,
                        ),
                        Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Icon(
                              Icons.volume_up_outlined,
                              color: Theme.of(context).colorScheme.primary,
                              size: 50,
                            ),
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "story",
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],

                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ButtonStyle(
                backgroundColor: WidgetStateColor.resolveWith(
                  (states) => Theme.of(context).colorScheme.primary,
                ),
              ),
              onPressed: toggleButton,
              label: Text(
                "Read Me a Story",
                style: Theme.of(context).textTheme.labelMedium,
              ),
              icon: Icon(Icons.music_note, color: Colors.white),
            ),
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }

  Future<void> initTTS() async {
    _flutterTts.getVoices
        .then((data) {
          List<Map> voices = List<Map>.from(data);
          voices = voices
              .where((voice) => voice['name'].contains('en'))
              .toList(); // Filter for English voices

          setState(() {
            _currentVoice = voices.first;
            setTTSVoice(_currentVoice);
          });
        })
        .catchError((error) {
          print("Error fetching voices: $error");
        });
  }

  void setTTSVoice(Map voice) {
    _flutterTts.setVoice({'name': voice['name'], 'locale': voice['locale']});
  }

  void speak(String text) {
    _flutterTts.speak(text);
    setState(() {
      isPlaying = true;
    });
  }

  void stop() {
    _flutterTts.stop();
    setState(() {
      isPlaying = false;
    });
  }

  void pause() {
    _flutterTts.pause();
    setState(() {
      isPlaying = false;
    });
  }

  void toggleButton() {
    if (isPlaying) {
      pause();
    } else {
      speak(
        "An ant saw another ant struggling to carry food. It stopped and helped its friend. Together they carried the food back to their colony.",
      );
    }
  }

  void getStories() {
    String jsonArrayString = '[{\"title\":\"The Lost Key\",\"story\":\"A boy named Rohan lost his house key on the way home. He searched everywhere and finally found it near a park bench. He learned to keep important things safely.\"},{\"title\":\"The Helpful Ant\",\"story\":\"An ant saw another ant struggling to carry food. It stopped and helped its friend. Together they carried the food back to their colony.\"},{\"title\":\"The Magic Seed\",\"story\":\"Maya planted a tiny seed in her garden. She watered it every day. Soon, a beautiful sunflower bloomed and brightened her yard.\"},{\"title\":\"The Brave Puppy\",\"story\":\"A small puppy heard strange noises outside at night. Instead of hiding, it barked loudly and alerted its owner. The noise was just a cat passing by.\"},{\"title\":\"The Paper Boat\",\"story\":\"During the rain, Aarav made a paper boat. He placed it in a puddle and watched it float away. It was a simple moment that made him smile.\"}]';
// Decode to a List of dynamic elements
    List<dynamic> dynamicList = jsonDecode(jsonArrayString) as List<dynamic>;
    for(int i = 0; i < dynamicList.length; i++){
      try{
      print(dynamicList[i]['title']);
      }catch(e){
        print(e);
      }
    }
    // print(dynamicList);
  }
}
