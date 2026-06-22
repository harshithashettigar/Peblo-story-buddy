# Peblo AI Story Buddy

A kid-friendly Flutter application built for the Peblo Flutter Developer Intern Challenge.

The app narrates a short story using Text-to-Speech (TTS) and automatically reveals a data-driven quiz when narration finishes.

---

## Framework Choice

I chose Flutter because it enables rapid cross-platform development, smooth animations, and efficient UI rendering while maintaining good performance on mid-range Android devices.

State management is implemented using Riverpod for predictable and scalable state handling.

---

## Features

### AI Story Buddy
- Kid-friendly UI
- Friendly robot buddy character
- Story display card
- Read Me a Story button

### Text-to-Speech Narration
- Narrates the story using Flutter TTS
- Handles loading and speaking states
- Supports retry on failure
- User-friendly error handling

### Data-Driven Quiz
The quiz is rendered from JSON data rather than hardcoded widgets.

Example:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

The renderer dynamically creates quiz options based on the JSON data, allowing future questions to contain any number of options without code changes.

---

## State Management

Riverpod is used to manage:

- Narration state
- Loading state
- Error state
- Quiz visibility state
- Selected answer state
- Success celebration state

This minimizes unnecessary widget rebuilds and keeps UI logic separated from business logic.

---

## Audio → Quiz Transition

The quiz is revealed automatically when narration finishes.

Flow:

1. User taps "Read Me a Story"
2. TTS begins narration
3. Narration completion callback is triggered
4. Quiz visibility state changes
5. Animated transition reveals the quiz

This creates a seamless experience for children.

---

## Wrong Answer Feedback

When a wrong answer is selected:

- Shake animation is triggered
- Visual feedback is shown
- Child can immediately try again

No progress is lost.

---

## Success State

When the correct answer is selected:

- Success message is displayed
- Buddy enters a happy state
- Celebration animation/confetti is shown

---

## Audio Loading & Failure Handling

Handled scenarios:

- TTS initialization delay
- Playback interruption
- Narration failure
- Unexpected errors

The app always returns to a recoverable state and allows retrying.

---

## Caching Approach

Current implementation uses the device-native TTS engine and therefore does not require remote audio caching.

If a cloud TTS provider such as ElevenLabs were used:

- Generated audio files would be cached locally
- Cached files would be reused on subsequent plays
- Old cache entries would be cleaned periodically

This would reduce bandwidth consumption and improve performance.

---

## Performance Profiling

Focus areas:

- Animation smoothness
- Widget rebuild count
- Frame rendering performance

Optimizations applied:

- Riverpod `select()` used to limit rebuilds
- `const` widgets used wherever possible
- Lightweight animations
- Minimal asset usage

Result:

- Smooth performance on mid-range Android devices (~3GB RAM)
- Stable frame rendering during animations

---

## Lightweight Device Optimization

Optimizations for modest hardware:

- Native TTS usage
- Minimal dependencies
- Reduced widget rebuilds
- Efficient state management
- Lightweight UI assets
- Small memory footprint

---

## AI Usage & Judgment

AI tools were used to:

- Review Flutter architecture
- Improve Riverpod state management
- Suggest error-handling approaches

One AI suggestion that was rejected:

Creating a complex backend simulation layer for quiz loading.

Reason:

The assessment required a local JSON-driven quiz, and adding unnecessary networking abstractions would increase complexity without providing user value.

Challenge encountered:

Triggering quiz visibility exactly when narration completed.

Solution:

Used TTS completion callbacks combined with Riverpod state updates to reliably reveal the quiz.

---

## Project Structure

```text
lib/
├── data/
├── models/
├── providers/
├── screens/
├── theme/
└── widgets/
```

---

## Running the Project

```bash
flutter pub get
flutter run
```

---

## Build Release APK

```bash
flutter build apk --release
```

APK Output:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## Demo Video

Add your Google Drive video link here.

---

## GitHub Repository

https://github.com/harshithashettigar/Peblo-story-buddy
