import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:peblo_story_buddy/main.dart';

void main() {
  testWidgets('renders story buddy title', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: PebloStoryBuddyApp()));

    expect(find.text('Peblo Story Buddy'), findsOneWidget);
    expect(find.text('Read Me a Story'), findsOneWidget);
  });
}
