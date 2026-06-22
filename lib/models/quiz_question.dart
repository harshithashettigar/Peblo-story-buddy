/// Data model for backend-served quiz questions.
class QuizQuestion {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  });

  final String question;
  final List<String> options;
  final String answer;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    if (rawOptions is! List) {
      throw FormatException('Quiz options must be a list.');
    }

    return QuizQuestion(
      question: json['question'] as String? ?? '',
      options: rawOptions.map((e) => e.toString()).toList(growable: false),
      answer: json['answer'] as String? ?? '',
    );
  }

  bool isCorrect(String selected) => selected == answer;
}
