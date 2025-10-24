# Streaming Markdown for Flutter

This enhanced version of `flutter_markdown` adds streaming text animation capabilities, similar to AI chat interfaces like ChatGPT and Claude.

## Features

✅ **Character-by-character streaming**  
✅ **Word-by-word streaming**  
✅ **Multiple animation presets** (ChatGPT, Claude, Typewriter, etc.)  
✅ **Programmatic control** (pause, resume, restart, skip)  
✅ **Full Markdown support** (tables, lists, code blocks, etc.)  
✅ **Progress tracking**  
✅ **Tap to skip animation**  
✅ **Auto-scrolling support**  

## Quick Start

### Basic Usage

```dart
import 'package:flutter_markdown/flutter_markdown.dart';

// Streaming markdown with animation
MarkdownBody.stream(
  data: '''# Hello World! 🌟

This is **streaming** markdown with *animated* text!

- First bullet point
- Second with `inline code`
- Third with [a link](https://flutter.dev)

> This blockquote will stream in smoothly!
''',
  streamingConfig: StreamingConfig.chatGPT(),
  onStreamingComplete: () => print('Animation finished!'),
)

// Normal markdown without animation (when streamingConfig is null)
MarkdownBody.stream(
  data: '# Regular Markdown\n\nThis displays instantly like normal MarkdownBody.',
  // streamingConfig: null (default - no animation)
)
```

### With Controller

```dart
final controller = StreamingMarkdownController();

MarkdownBody.stream(
  data: markdownContent,
  streamingConfig: StreamingConfig.claude(),
  streamingController: controller,
  onStreamingComplete: () => print('Done streaming!'),
)

// Control programmatically
controller.pause();
controller.resume(); 
controller.restart();
controller.skipToEnd();

// Listen to progress
controller.addListener(() {
  print('Progress: ${(controller.progress * 100).toInt()}%');
  print('State: ${controller.state}');
});
```

### Key Features

- **Drop-in replacement**: `MarkdownBody.stream()` works exactly like `MarkdownBody()` 
- **Optional animation**: When `streamingConfig` is null, behaves like normal MarkdownBody
- **Full compatibility**: Supports all existing MarkdownBody properties
- **No scrolling**: Focused on content display, not scrolling (use SingleChildScrollView if needed)

## Animation Presets

### ChatGPT Style
Fast character-by-character streaming with subtle fade-in:
```dart
StreamingConfig.chatGPT()
// typingSpeed: 15ms
// wordByWord: false  
// fadeInEnabled: true
```

### Claude Style  
Smooth word-by-word streaming with gentle animation:
```dart
StreamingConfig.claude()
// typingSpeed: 80ms
// wordByWord: true
// fadeInEnabled: true
```

### Typewriter Style
Classic typewriter effect without fade-in:
```dart
StreamingConfig.typewriter()
// typingSpeed: 50ms
// wordByWord: false
// fadeInEnabled: false
```

### Very Fast Style
Ultra-fast streaming for rapid content display:
```dart
StreamingConfig.veryFast()
// typingSpeed: 5ms
// wordByWord: false
// chunkSize: 3 (3 chars at once)
// fadeInEnabled: false
```

### Instant (No Animation)
Immediate display with no animation:
```dart
StreamingConfig.instant()
// typingSpeed: 0ms
// animationsEnabled: false
// Shows all text immediately
```

### Custom Configuration
```dart
StreamingConfig(
  typingSpeed: Duration(milliseconds: 30),
  wordByWord: true,
  chunkSize: 2, // Characters/words per step
  fadeInEnabled: true,
  fadeInDuration: Duration(milliseconds: 200),
  fadeInCurve: Curves.easeInOut,
  animationsEnabled: true,
)
```

## Controller API

### Properties
- `StreamingState state` - Current animation state (idle, animating, completed)
- `double progress` - Animation progress (0.0 to 1.0)  
- `bool isPaused` - Whether animation is paused

### Methods
- `pause()` - Pause the animation
- `resume()` - Resume the animation
- `restart()` - Restart from beginning
- `skipToEnd()` - Jump to complete text

### States
- `StreamingState.idle` - Not started
- `StreamingState.animating` - Currently streaming
- `StreamingState.completed` - Finished

## Compatibility

The streaming widgets maintain full API compatibility with standard `flutter_markdown` widgets:

- All existing properties work (styleSheet, onTapLink, builders, etc.)
- Drop-in replacement for `MarkdownBody` and `Markdown`
- Same theming and customization options
- Supports all Markdown syntax extensions

## Examples

### Interactive Demo
```dart
class StreamingDemo extends StatefulWidget {
  @override
  _StreamingDemoState createState() => _StreamingDemoState();
}

class _StreamingDemoState extends State<StreamingDemo> {
  final controller = StreamingMarkdownController();
  
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Control buttons
        Row(
          children: [
            ElevatedButton(
              onPressed: controller.restart,
              child: Text('Restart'),
            ),
            ElevatedButton(
              onPressed: controller.isPaused ? controller.resume : controller.pause,
              child: Text(controller.isPaused ? 'Resume' : 'Pause'),
            ),
          ],
        ),
        
        // Progress indicator
        AnimatedBuilder(
          animation: controller,
          builder: (context, child) => LinearProgressIndicator(
            value: controller.progress,
          ),
        ),
        
        // Streaming content
        Expanded(
          child: StreamingMarkdownScrollable(
            data: myMarkdownContent,
            config: StreamingConfig.chatGPT(),
            controller: controller,
          ),
        ),
      ],
    );
  }
}
```

### Different Animation Styles
```dart
// Fast and snappy like ChatGPT
StreamingMarkdown(
  data: content,
  config: StreamingConfig.chatGPT(),
)

// Smooth and elegant like Claude  
StreamingMarkdown(
  data: content,
  config: StreamingConfig.claude(),
)

// Classic typewriter
StreamingMarkdown(
  data: content, 
  config: StreamingConfig.typewriter(),
)

// Instant (no animation)
StreamingMarkdown(
  data: content,
  config: StreamingConfig.instant(),
)
```

## Tips

1. **Performance**: Use `StreamingConfig.instant()` for long documents when animation isn't needed

2. **User Experience**: Enable tap-to-skip for better UX:
   ```dart
   // Tap anywhere on the content to skip to end
   // This is enabled by default
   ```

3. **Responsive Design**: The streaming works well with different screen sizes and orientations

4. **Accessibility**: The final rendered content is fully accessible with screen readers

5. **Testing**: Use `StreamingConfig.instant()` in tests to avoid waiting for animations

## Migration

Existing `flutter_markdown` code can easily adopt streaming:

```dart
// Before
MarkdownBody(data: content)

// After  
StreamingMarkdown(data: content)

// Before
Markdown(data: content)

// After
StreamingMarkdownScrollable(data: content)
```

All existing properties and callbacks work exactly the same!