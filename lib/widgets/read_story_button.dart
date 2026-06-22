import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/story_buddy_provider.dart';
import '../theme/peblo_theme.dart';

class ReadStoryButton extends ConsumerWidget {
  const ReadStoryButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(storyBuddyProvider);
    final notifier = ref.read(storyBuddyProvider.notifier);

    final label = switch (state.narrationPhase) {
      NarrationPhase.preparing => 'Getting Ready...',
      NarrationPhase.speaking => 'Pip is Reading...',
      NarrationPhase.completed => 'Read Again',
      NarrationPhase.error => 'Try Again',
      NarrationPhase.idle => 'Read Me a Story',
    };

    final icon = switch (state.narrationPhase) {
      NarrationPhase.preparing => Icons.hourglass_top_rounded,
      NarrationPhase.speaking => Icons.volume_up_rounded,
      NarrationPhase.error => Icons.refresh_rounded,
      _ => Icons.auto_stories_rounded,
    };

    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: state.isNarrationBusy ? null : notifier.readStory,
        icon: state.isPreparing
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
            : Icon(icon),
        label: Text(label),
      ),
    );
  }
}

class NarrationStatusBanner extends ConsumerWidget {
  const NarrationStatusBanner({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      storyBuddyProvider.select(
        (s) => (s.narrationPhase, s.errorMessage),
      ),
    );

    final (phase, error) = state;

    if (phase == NarrationPhase.error && error != null) {
      return _StatusCard(
        color: PebloColors.errorRose,
        icon: Icons.sentiment_dissatisfied_rounded,
        message: error,
      );
    }

    if (phase == NarrationPhase.preparing) {
      return const _StatusCard(
        color: PebloColors.sunshine,
        icon: Icons.bolt_rounded,
        message: 'Pip is warming up his voice...',
      );
    }

    if (phase == NarrationPhase.speaking) {
      return const _StatusCard(
        color: PebloColors.skyBlue,
        icon: Icons.hearing_rounded,
        message: 'Listen closely — here comes the adventure!',
      );
    }

    return const SizedBox.shrink();
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({
    required this.color,
    required this.icon,
    required this.message,
  });

  final Color color;
  final IconData icon;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: PebloColors.deepPurple,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
