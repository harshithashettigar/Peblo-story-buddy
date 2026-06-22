import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../data/story_content.dart';
import '../models/quiz_question.dart';

enum NarrationPhase { idle, preparing, speaking, completed, error }

enum QuizPhase { hidden, visible, success }

enum BuddyMood { neutral, reading, happy, encouraging }

@immutable
class StoryBuddyState {
  StoryBuddyState({
    this.narrationPhase = NarrationPhase.idle,
    this.quizPhase = QuizPhase.hidden,
    this.buddyMood = BuddyMood.neutral,
    this.errorMessage,
    this.selectedOption,
    this.shakeNonce = 0,
    this.showConfetti = false,
    QuizQuestion? quiz,
  }) : quiz = quiz ?? StoryContent.quiz;

  final NarrationPhase narrationPhase;
  final QuizPhase quizPhase;
  final BuddyMood buddyMood;
  final String? errorMessage;
  final String? selectedOption;
  final int shakeNonce;
  final bool showConfetti;
  final QuizQuestion quiz;

  bool get isPreparing => narrationPhase == NarrationPhase.preparing;
  bool get isSpeaking => narrationPhase == NarrationPhase.speaking;
  bool get isNarrationBusy => isPreparing || isSpeaking;
  bool get canStartNarration =>
      narrationPhase == NarrationPhase.idle ||
      narrationPhase == NarrationPhase.completed ||
      narrationPhase == NarrationPhase.error;
  bool get showQuiz => quizPhase != QuizPhase.hidden;
  bool get isQuizSuccess => quizPhase == QuizPhase.success;

  StoryBuddyState copyWith({
    NarrationPhase? narrationPhase,
    QuizPhase? quizPhase,
    BuddyMood? buddyMood,
    String? errorMessage,
    bool clearError = false,
    String? selectedOption,
    bool clearSelection = false,
    int? shakeNonce,
    bool? showConfetti,
    QuizQuestion? quiz,
  }) {
    return StoryBuddyState(
      narrationPhase: narrationPhase ?? this.narrationPhase,
      quizPhase: quizPhase ?? this.quizPhase,
      buddyMood: buddyMood ?? this.buddyMood,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      selectedOption:
          clearSelection ? null : (selectedOption ?? this.selectedOption),
      shakeNonce: shakeNonce ?? this.shakeNonce,
      showConfetti: showConfetti ?? this.showConfetti,
      quiz: quiz ?? this.quiz,
    );
  }
}

class StoryBuddyNotifier extends StateNotifier<StoryBuddyState> {
  StoryBuddyNotifier() : super(StoryBuddyState()) {
    _initTts();
  }

  final FlutterTts _tts = FlutterTts();
  bool _handlersRegistered = false;
  bool _disposed = false;

  Future<void> _initTts() async {
    try {
      await _tts.setLanguage('en-IN');
      await _tts.setSpeechRate(0.45);
      await _tts.setPitch(1.1);
      await _tts.setVolume(1.0);
      await _tts.awaitSpeakCompletion(true);
      _registerHandlers();
    } catch (_) {
      // Initialization errors surface when the user taps play.
    }
  }

  void _registerHandlers() {
    if (_handlersRegistered) return;
    _handlersRegistered = true;

    _tts.setStartHandler(() {
      if (_disposed) return;
      state = state.copyWith(
        narrationPhase: NarrationPhase.speaking,
        buddyMood: BuddyMood.reading,
        clearError: true,
      );
    });

    _tts.setCompletionHandler(() {
      if (_disposed) return;
      state = state.copyWith(
        narrationPhase: NarrationPhase.completed,
        quizPhase: QuizPhase.visible,
        buddyMood: BuddyMood.encouraging,
      );
    });

    _tts.setErrorHandler((message) {
      if (_disposed) return;
      state = state.copyWith(
        narrationPhase: NarrationPhase.error,
        buddyMood: BuddyMood.neutral,
        errorMessage: 'Oops! Pip could not read the story. Tap to try again!',
      );
    });

    _tts.setCancelHandler(() {
      if (_disposed) return;
      if (state.narrationPhase == NarrationPhase.speaking) {
        state = state.copyWith(
          narrationPhase: NarrationPhase.idle,
          buddyMood: BuddyMood.neutral,
        );
      }
    });
  }

  Future<void> readStory() async {
    if (!state.canStartNarration) return;

    state = state.copyWith(
      narrationPhase: NarrationPhase.preparing,
      quizPhase: QuizPhase.hidden,
      buddyMood: BuddyMood.reading,
      clearError: true,
      clearSelection: true,
      showConfetti: false,
    );

    try {
      await _tts.stop();
      final languages = await _tts.getLanguages;
      if (languages is List && languages.isNotEmpty) {
        final preferred = languages.cast<String>().firstWhere(
              (lang) => lang.startsWith('en'),
              orElse: () => languages.first as String,
            );
        await _tts.setLanguage(preferred);
      }

      final result = await _tts.speak(StoryContent.storyText);
      if (result != 1) {
        throw Exception('TTS engine rejected speak request.');
      }
    } catch (_) {
      if (_disposed) return;
      state = state.copyWith(
        narrationPhase: NarrationPhase.error,
        buddyMood: BuddyMood.neutral,
        errorMessage:
            'Hmm, something went wrong. Check your device audio and try again!',
      );
    }
  }

  void selectAnswer(String option) {
    if (state.isQuizSuccess || !state.showQuiz) return;

    if (state.quiz.isCorrect(option)) {
      state = state.copyWith(
        selectedOption: option,
        quizPhase: QuizPhase.success,
        buddyMood: BuddyMood.happy,
        showConfetti: true,
      );
      return;
    }

    state = state.copyWith(
      selectedOption: option,
      shakeNonce: state.shakeNonce + 1,
      buddyMood: BuddyMood.encouraging,
    );
  }

  void dismissConfetti() {
    if (!state.showConfetti) return;
    state = state.copyWith(showConfetti: false);
  }

  /// Swap in a new backend quiz payload without touching UI code.
  void loadQuiz(Map<String, dynamic> json) {
    state = state.copyWith(
      quiz: QuizQuestion.fromJson(json),
      quizPhase: QuizPhase.hidden,
      clearSelection: true,
      showConfetti: false,
      buddyMood: BuddyMood.neutral,
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _tts.stop();
    super.dispose();
  }
}

final storyBuddyProvider =
    StateNotifierProvider<StoryBuddyNotifier, StoryBuddyState>(
  (ref) => StoryBuddyNotifier(),
);
