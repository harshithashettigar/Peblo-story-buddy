import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/story_buddy_provider.dart';
import '../theme/peblo_theme.dart';
import '../widgets/buddy_avatar.dart';
import '../widgets/quiz_panel.dart';
import '../widgets/read_story_button.dart';
import '../widgets/story_card.dart';

class StoryBuddyScreen extends ConsumerWidget {
  const StoryBuddyScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final buddyMood = ref.watch(
      storyBuddyProvider.select((s) => s.buddyMood),
    );
    final showQuiz = ref.watch(
      storyBuddyProvider.select((s) => s.showQuiz),
    );

    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [PebloColors.cream, Color(0xFFFFE8F5), PebloColors.cream],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Peblo Story Buddy',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Adventures with Pip the Robot',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: PebloColors.purple.withValues(alpha: 0.7),
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                      const SizedBox(height: 20),
                      BuddyAvatar(mood: buddyMood),
                      const SizedBox(height: 24),
                      const ReadStoryButton(),
                      const SizedBox(height: 12),
                      const NarrationStatusBanner(),
                      const SizedBox(height: 20),
                      const StoryCard(),
                      const SizedBox(height: 20),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 450),
                        switchInCurve: Curves.easeOutCubic,
                        switchOutCurve: Curves.easeInCubic,
                        transitionBuilder: (child, animation) {
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.08),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: showQuiz
                            ? const QuizPanel(key: ValueKey('quiz'))
                            : const _QuizPlaceholder(key: ValueKey('placeholder')),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _QuizPlaceholder extends StatelessWidget {
  const _QuizPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: PebloColors.softLavender,
          width: 2,
          strokeAlign: BorderSide.strokeAlignInside,
        ),
      ),
      child: Row(
        children: [
          const Text('🔒', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Listen to the full story — then a fun quiz will appear!',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: PebloColors.deepPurple.withValues(alpha: 0.7),
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
