import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_story_buddy/models/quiz_question.dart';

void main() {
  group('QuizQuestion', () {
    test('parses JSON with four options', () {
      final quiz = QuizQuestion.fromJson({
        'question': "What colour was Pip the Robot's lost gear?",
        'options': ['Red', 'Green', 'Blue', 'Yellow'],
        'answer': 'Blue',
      });

      expect(quiz.question, contains('Pip'));
      expect(quiz.options, hasLength(4));
      expect(quiz.isCorrect('Blue'), isTrue);
      expect(quiz.isCorrect('Red'), isFalse);
    });

    test('supports variable option counts', () {
      final three = QuizQuestion.fromJson({
        'question': 'Pick one',
        'options': ['A', 'B', 'C'],
        'answer': 'B',
      });
      final five = QuizQuestion.fromJson({
        'question': 'Pick one',
        'options': ['A', 'B', 'C', 'D', 'E'],
        'answer': 'E',
      });

      expect(three.options, hasLength(3));
      expect(five.options, hasLength(5));
    });
  });
}
