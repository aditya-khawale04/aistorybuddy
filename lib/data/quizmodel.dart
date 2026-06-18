class Quiz {
  final String question;
  final String answer;
  final List<dynamic> options;

  Quiz({required this.question, required this.answer, required this.options});

  // Factory to create a Story from JSON data
  factory Quiz.fromJson(Map<String, dynamic> json) {
    return Quiz(
      question: json['question'],
      answer: json['answer'],
      options: json['options'],
    );
  }
}
