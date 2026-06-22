import 'dart:math';

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_question.dart';
import '../providers/story_buddy_provider.dart';
import '../theme/peblo_theme.dart';

/// Renders any quiz JSON payload — options count is fully dynamic.
class QuizPanel extends ConsumerStatefulWidget {
  const QuizPanel({super.key});

  @override
  ConsumerState<QuizPanel> createState() => _QuizPanelState();
}

class _QuizPanelState extends ConsumerState<QuizPanel>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;
  late final ConfettiController _confettiController;

  static const _optionColors = [
    PebloColors.coral,
    PebloColors.skyBlue,
    PebloColors.mint,
    PebloColors.sunshine,
    PebloColors.purple,
  ];

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -12.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -12.0, end: 12.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 12.0, end: -8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: 0.0), weight: 1),
    ]).animate(CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut));

    _confettiController =
        ConfettiController(duration: const Duration(seconds: 2));
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  void _handleShake(int nonce) {
    HapticFeedback.mediumImpact();
    _shakeController.forward(from: 0);
  }

  void _handleConfetti() {
    _confettiController.play();
    HapticFeedback.heavyImpact();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<StoryBuddyState>(storyBuddyProvider, (previous, next) {
      if (previous?.shakeNonce != next.shakeNonce) {
        _handleShake(next.shakeNonce);
      }
      if (next.showConfetti && previous?.showConfetti != true) {
        _handleConfetti();
      }
    });

    final state = ref.watch(storyBuddyProvider);
    if (!state.showQuiz) return const SizedBox.shrink();

    final quiz = state.quiz;

    return RepaintBoundary(
      child: Stack(
        clipBehavior: Clip.none,
        alignment: Alignment.topCenter,
        children: [
          AnimatedBuilder(
            animation: _shakeAnimation,
            builder: (context, child) {
              return Transform.translate(
                offset: Offset(_shakeAnimation.value, 0),
                child: child,
              );
            },
            child: _QuizCard(
              quiz: quiz,
              selectedOption: state.selectedOption,
              isSuccess: state.isQuizSuccess,
              onSelect: ref.read(storyBuddyProvider.notifier).selectAnswer,
              optionColors: _optionColors,
            ),
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confettiController,
              blastDirection: pi / 2,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 18,
              maxBlastForce: 28,
              minBlastForce: 12,
              gravity: 0.15,
              colors: const [
                PebloColors.coral,
                PebloColors.mint,
                PebloColors.sunshine,
                PebloColors.skyBlue,
                PebloColors.purple,
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuizCard extends StatelessWidget {
  const _QuizCard({
    required this.quiz,
    required this.selectedOption,
    required this.isSuccess,
    required this.onSelect,
    required this.optionColors,
  });

  final QuizQuestion quiz;
  final String? selectedOption;
  final bool isSuccess;
  final ValueChanged<String> onSelect;
  final List<Color> optionColors;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isSuccess ? PebloColors.mint.withValues(alpha: 0.12) : Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isSuccess ? PebloColors.mint : PebloColors.purple,
          width: isSuccess ? 3 : 2,
        ),
        boxShadow: [
          BoxShadow(
            color: PebloColors.purple.withValues(alpha: 0.1),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                isSuccess ? '🎉' : '🧩',
                style: const TextStyle(fontSize: 22),
              ),
              const SizedBox(width: 8),
              Text(
                isSuccess ? 'Success!' : 'Quick Quiz!',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      color: isSuccess ? PebloColors.mint : PebloColors.purple,
                    ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            quiz.question,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
          const SizedBox(height: 16),
          ...List.generate(quiz.options.length, (index) {
            final option = quiz.options[index];
            final color = optionColors[index % optionColors.length];
            final isSelected = selectedOption == option;
            final isCorrectSelection = isSuccess && quiz.isCorrect(option);

            return Padding(
              padding: EdgeInsets.only(
                bottom: index == quiz.options.length - 1 ? 0 : 10,
              ),
              child: _OptionButton(
                label: option,
                color: color,
                isSelected: isSelected,
                isCorrect: isCorrectSelection,
                isDisabled: isSuccess,
                onTap: () => onSelect(option),
              ),
            );
          }),
          if (isSuccess) ...[
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: PebloColors.mint.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.star_rounded, color: PebloColors.purple),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Brilliant! Pip found his blue gear thanks to you!',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: PebloColors.deepPurple,
                          ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.label,
    required this.color,
    required this.isSelected,
    required this.isCorrect,
    required this.isDisabled,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool isSelected;
  final bool isCorrect;
  final bool isDisabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final borderColor = isCorrect
        ? PebloColors.mint
        : isSelected
            ? PebloColors.errorRose
            : color.withValues(alpha: 0.5);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isDisabled ? null : onTap,
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          decoration: BoxDecoration(
            color: isCorrect
                ? PebloColors.mint.withValues(alpha: 0.25)
                : color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: borderColor, width: 2),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      label[0].toUpperCase(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                if (isCorrect)
                  const Icon(Icons.check_circle_rounded, color: PebloColors.mint),
                if (isSelected && !isCorrect)
                  const Icon(Icons.close_rounded, color: PebloColors.errorRose),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
