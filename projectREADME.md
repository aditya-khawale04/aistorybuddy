# AI Story Buddy

An interactive, cross-platform story and quiz application designed for kids. It features read-along audio (TTS), dynamic story rendering, and an interactive, data-driven quiz system with micro-animations.

## Project Setup Instructions

### Prerequisites

* Flutter SDK (latest stable version recommended)
* Dart SDK
* Android Studio, IntelliJ, or VS Code with Flutter/Dart extensions installed
* An emulator or physical device for testing (Android or iOS)

### Installation & Running

Clone the repository (or navigate to the extracted project directory):

```bash
git clone https://github.com/aditya-khawale04/aistorybuddy
cd aistorybuddy
```

Install dependencies:

Fetch all required packages, including `flutter_tts` and `confetti`.

```bash
flutter pub get
```

Run the application:

Launch the app on your connected device or emulator.

```bash
flutter run
```

## Design Brief & Prototyping (Google Stitch)

The visual language, layout, and component architecture for AI Story Buddy were initially conceptualized and prototyped using **Stitch (by Google)**.

* **Design System Integration:** Leveraging Stitch allowed for rapid iteration of a kid-friendly, vibrant, and accessible UI. Design tokens for Material 3 (colors, typography, padding, and corner radii) were defined in Stitch and seamlessly bridged into Flutter's `ThemeData`.
* **Component Mapping:** The visual states for the dynamic quiz cards, bottom progress indicators, and micro-interactions (like the shake animation) were planned out in Stitch. This visual brief provided a precise blueprint, ensuring that the transition from a high-fidelity design prototype to native Flutter code was pixel-perfect and logically structured before any Dart code was written.

## Framework Choice

**Framework:** Flutter

**Why:** Flutter was chosen because it allows us to build a high-performance, natively compiled application for both iOS and Android from a single codebase. Its rich widget catalog, excellent support for custom theming (Material 3), and robust animation engine made it the perfect choice for executing the premium, interactive UI designed in Stitch (like the PageView slide mechanics and quiz micro-interactions).

## State Management & Transitions

### Audio to Quiz Transition

We utilized a `PageView` to handle the transition between the story reading phase and the quiz phase seamlessly, without layout jumping or vertical scrolling.

* **Audio State:** The `flutter_tts` package handles the audio. We attached a `setCompletionHandler` to listen for when the story finishes.
* **Transition:** State is managed locally using `setState`. When the user swipes to the next slide (the Quiz Page), the `onPageChanged` callback fires, updates the bottom progress bar, and automatically calls `stop()` on the TTS engine if audio was still playing, preventing overlapping audio.

## Data-Driven Quiz Architecture

The quiz UI is completely decoupled from the data, making it highly scalable:

* **Dynamic Generation:** Instead of hardcoding widgets, the app parses a local `quiz.json` file into `Quiz` model objects.
* **Flexible Options:** The UI uses `.map()` on the options array (`_quiz[_curerntIndexOfQuestion].options.map(...)`) to dynamically generate the `RadioListTile` options. This means the app natively supports questions with 2 options, 4 options, or any other number without breaking the UI.

## Caching Approach

### Current (Local Assets)

Data is currently bundled as local JSON assets and loaded into memory via `rootBundle` during `initState()`.

### Remote Caching Strategy (Future)

If stories and audio are moved to a remote server, we would implement `shared_preferences` or a lightweight NoSQL database like `Hive` to cache the JSON text. For remote audio files, we would use the `path_provider` and `dio` packages to download the `.mp3` files to the device's local application document directory upon first read, ensuring they are available instantly and offline for subsequent reads.

## Audio Loading & Failure States

Audio is handled via the `flutter_tts` plugin.

* **Initialization:** Voices are fetched asynchronously in `initState`. We implemented a robust try/catch block during `initTTS()`.
* **Fallback:** It safely filters for English voices (`voice['name'].toString().toLowerCase().contains('en')`). If fetching voices fails, the error is caught, preventing app crashes. If no voices are available, the app gracefully falls back to the system's default text rendering.

## Performance Profiling & Optimization

### What was measured

Widget rebuilds and frame rendering times during state changes (like playing audio or typing).

### What was changed

* **FutureBuilder to State Caching:** Initially, data was loaded directly inside the `build` method using a `FutureBuilder`. This caused the app to re-parse the JSON file every single time a button was pressed (e.g., Play/Pause). We moved data fetching to `initState` and cached the result in memory (`_stories` and `_quiz` lists).
* **Animation Isolation:** For the quiz shake animation, we wrapped only the specific button in an `AnimatedBuilder`, rather than calling `setState` on the whole page during every frame of the shake.

### Result

Eliminated UI flickering, reduced memory overhead, and ensured a smooth 60fps even on mid-range devices.

## Optimizing for Mid-Range Android

To keep the app lightweight:

* Used `const` constructors extensively to reduce garbage collection overhead.
* Avoided heavy database packages (like Firestore or Isar) for read-only built-in data, relying on fast JSON asset parsing instead.
* Employed `SingleChildScrollView` inside `Expanded` widgets to handle long text gracefully without instantiating heavy list views.

## AI Usage & Judgment

I initially mapped the UI using Google Stitch and implemented the core logic and base UI independently. Afterward, I used AI (Gemini) to enhance the UI polish, specifically for mapping out the complex micro-interaction logic (like the quiz animations) and seamlessly integrating the design system tokens extracted from Stitch.

* **Rejected Suggestion:** Gemini suggested implementing a full local database (Hive/Isar) to store the stories. I rejected this as overkill for static, read-only content, opting for lightweight JSON asset parsing to keep the app size small.
* **Issue Resolution:** An AI-suggested `RadioGroup` implementation disabled the quiz buttons due to Dart's implicit type erasure. I manually debugged and resolved the issue by explicitly typing the generic parameters (`RadioGroup<String>`).