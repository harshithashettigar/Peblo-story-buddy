import '../models/quiz_question.dart';

/// Simulates content served by the Peblo backend.
abstract final class StoryContent {
  static const storyText =
      'Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...';

  /// Quiz payload — swap this JSON for any future question without UI changes.
  static const quizJson = <String, dynamic>{
    'question': "What colour was Pip the Robot's lost gear?",
    'options': ['Red', 'Green', 'Blue', 'Yellow'],
    'answer': 'Blue',
  };

  static QuizQuestion get quiz => QuizQuestion.fromJson(quizJson);
}
