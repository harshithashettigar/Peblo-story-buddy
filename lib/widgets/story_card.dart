import 'package:flutter/material.dart';

import '../data/story_content.dart';
import '../theme/peblo_theme.dart';

class StoryCard extends StatelessWidget {
  const StoryCard({super.key});

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: PebloColors.softLavender, width: 2),
          boxShadow: [
            BoxShadow(
              color: PebloColors.deepPurple.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Text('✨', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(
                  'Story Time',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: PebloColors.coral,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              StoryContent.storyText,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}
