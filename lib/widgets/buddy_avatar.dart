import 'package:flutter/material.dart';

import '../providers/story_buddy_provider.dart';
import '../theme/peblo_theme.dart';

class BuddyAvatar extends StatelessWidget {
  const BuddyAvatar({super.key, required this.mood});

  final BuddyMood mood;

  @override
  Widget build(BuildContext context) {
    final (emoji, label) = switch (mood) {
      BuddyMood.neutral => ('🤖', 'Pip Buddy'),
      BuddyMood.reading => ('📖', 'Reading...'),
      BuddyMood.happy => ('🌟', 'Yay!'),
      BuddyMood.encouraging => ('💪', 'Try again!'),
    };

    return RepaintBoundary(
      child: Column(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutBack,
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [PebloColors.skyBlue, PebloColors.purple],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: PebloColors.purple.withValues(alpha: 0.25),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Center(
              child: Text(
                emoji,
                style: TextStyle(
                  fontSize: mood == BuddyMood.happy ? 56 : 48,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: PebloColors.softLavender, width: 2),
            ),
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                    color: PebloColors.purple,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
