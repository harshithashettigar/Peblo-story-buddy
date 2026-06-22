# Peblo AI Story Buddy

A kid-friendly, single-screen Flutter app for the Peblo assessment challenge. Pip the robot reads a short story aloud, then a data-driven quiz appears when narration finishes.

Built for **mid-range Android devices (~3 GB RAM)** — lightweight dependencies, `RepaintBoundary` around animations, and Riverpod `select` to minimize rebuilds.

## Features

- Vibrant, gamified UI with an AI Buddy character
- **Native TTS** via `flutter_tts` (device engine, no network required)
- Loading, speaking, error, and retry states
- **Data-driven quiz** rendered from JSON (supports 3–5+ options without code changes)
- Wrong answer: card shake + haptic feedback
- Correct answer: confetti, buddy celebration, success state

## Project structure

```
lib/
  data/story_content.dart      # Story text + quiz JSON payload
  models/quiz_question.dart    # JSON → model
  providers/story_buddy_provider.dart  # Riverpod state (TTS + quiz)
  screens/story_buddy_screen.dart
  theme/peblo_theme.dart
  widgets/                     # Buddy, story card, quiz, buttons
```

## Getting started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) 3.16+
- Android Studio or VS Code with Flutter extension
- Android emulator or physical device (API 21+)

### Run

```bash
cd peblo-story-buddy
flutter pub get
flutter run
```

### Test

```bash
flutter test
```

## State management

Uses **Riverpod** (`StateNotifierProvider`) for:

| State | Values |
|-------|--------|
| Narration | `idle` → `preparing` → `speaking` → `completed` / `error` |
| Quiz | `hidden` → `visible` → `success` |
| Buddy mood | `neutral`, `reading`, `encouraging`, `happy` |

Quiz appears automatically when TTS `setCompletionHandler` fires.

## Swapping quiz content

Replace the JSON in `lib/data/story_content.dart` or call `loadQuiz(json)` on the notifier — the UI adapts to any option count:

```dart
ref.read(storyBuddyProvider.notifier).loadQuiz({
  'question': 'New question?',
  'options': ['A', 'B', 'C', 'D', 'E'],
  'answer': 'C',
});
```

## Performance notes

- `RepaintBoundary` on avatar, story card, and quiz animations
- `ref.watch(provider.select(...))` limits widget rebuilds
- Single `AnimationController` for shake; confetti only on success
- No heavy font packages or network images

## Optional enhancements

- **ElevenLabs TTS**: add `http` + API key, fetch audio in `preparing` state, play with `audioplayers`
- **Pipelined ALU** — N/A here; for Peblo: Lottie buddy asset, sound effects, star rewards

## Brand colours (wireframe guide)

| Token | Hex |
|-------|-----|
| Coral | `#FF6B35` |
| Purple | `#7B2CBF` |
| Sky Blue | `#4CC9F0` |
| Cream | `#FFF8F0` |
| Mint | `#06D6A0` |

---

*Peblo assessment submission — Flutter implementation*
