import 'package:flutter/material.dart';

class QuizePage extends StatefulWidget {
  const QuizePage({super.key, required this.title});

  final String title;

  @override
  State<QuizePage> createState() => _QuizePageState();
}

class _QuizePageState extends State<QuizePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Theme.of(context).colorScheme.primary,
      ),
      body: const Center(child: Text('quize')),
    );
  }
}
