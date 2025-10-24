import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

void main() {
  runApp(const StreamingMarkdownDemoApp());
}

class StreamingMarkdownDemoApp extends StatelessWidget {
  const StreamingMarkdownDemoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Streaming Markdown Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const StreamingMarkdownDemo(),
    );
  }
}

class StreamingMarkdownDemo extends StatefulWidget {
  const StreamingMarkdownDemo({super.key});

  @override
  State<StreamingMarkdownDemo> createState() => _StreamingMarkdownDemoState();
}

class _StreamingMarkdownDemoState extends State<StreamingMarkdownDemo> {
  final StreamingMarkdownController _controller = StreamingMarkdownController();
  StreamingConfig _currentConfig = const StreamingConfig.chatGPT();
  String _selectedDemo = 'ChatGPT Style';

  static const String sampleMarkdown = '''# Welcome to Streaming Markdown! 🚀

This is a **demonstration** of streaming markdown functionality, similar to what you see in AI chat interfaces like ChatGPT and Claude.

## Features

- ✅ **Character-by-character** streaming
- ✅ **Word-by-word** streaming  
- ✅ **Customizable animations**
- ✅ **Full Markdown support**
- ✅ **Programmatic control**

## Code Example

Here's how to use it:

```dart
StreamingMarkdown(
  data: "# Hello World\\n\\nThis is **streaming** markdown!",
  config: StreamingConfig.chatGPT(),
  onComplete: () => print('Animation complete!'),
)
```

### Lists Work Too!

1. First item with **bold** text
2. Second item with *italic* text
3. Third item with `code` text

- Bullet point one
- Bullet point two with [a link](https://flutter.dev)
- Bullet point three

> This is a blockquote that will stream in smoothly!

---

**Try the different animation styles** using the buttons below to see how each one feels. You can pause, resume, restart, or skip to the end at any time!
''';

  final Map<String, StreamingConfig> configs = {
    'ChatGPT Style': const StreamingConfig.chatGPT(),
    'Claude Style': const StreamingConfig.claude(),
    'Typewriter': const StreamingConfig.typewriter(),
    'Custom Fast': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 10),
      wordByWord: false,
      fadeInEnabled: true,
      fadeInDuration: Duration(milliseconds: 100),
    ),
    'Custom Slow': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 150),
      wordByWord: true,
      fadeInEnabled: true,
      fadeInDuration: Duration(milliseconds: 400),
    ),
    'Instant': const StreamingConfig.instant(),
  };

  void _changeConfig(String configName) {
    setState(() {
      _selectedDemo = configName;
      _currentConfig = configs[configName]!;
    });
    _controller.restart();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Streaming Markdown Demo'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          // Control Panel
          Container(
            padding: const EdgeInsets.all(16),
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Animation Style:',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: configs.keys.map((configName) {
                    final isSelected = configName == _selectedDemo;
                    return FilterChip(
                      label: Text(configName),
                      selected: isSelected,
                      onSelected: (_) => _changeConfig(configName),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                // Control Buttons
                Row(
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _controller.restart(),
                      icon: const Icon(Icons.replay),
                      label: const Text('Restart'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _controller.isPaused
                          ? () => _controller.resume()
                          : () => _controller.pause(),
                      icon: Icon(
                        _controller.isPaused ? Icons.play_arrow : Icons.pause,
                      ),
                      label: Text(_controller.isPaused ? 'Resume' : 'Pause'),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _controller.skipToEnd(),
                      icon: const Icon(Icons.skip_next),
                      label: const Text('Skip'),
                    ),
                    const Spacer(),
                    // Progress indicator
                    AnimatedBuilder(
                      animation: _controller,
                      builder: (context, child) {
                        return Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Progress: ${(_controller.progress * 100).toInt()}%',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                            SizedBox(
                              width: 100,
                              child: LinearProgressIndicator(
                                value: _controller.progress,
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Streaming Markdown Content
          Expanded(
            child: StreamingMarkdownScrollable(
              data: sampleMarkdown,
              config: _currentConfig,
              controller: _controller,
              onComplete: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Streaming animation completed!'),
                    duration: Duration(seconds: 2),
                  ),
                );
              },
              styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                  .copyWith(
                blockquoteDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                  border: Border(
                    left: BorderSide(
                      color: Theme.of(context).colorScheme.primary,
                      width: 4,
                    ),
                  ),
                ),
                codeblockDecoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('About Streaming Markdown'),
              content: const Text(
                'This demo shows how to add streaming text animation to the flutter_markdown package. '
                'The implementation provides smooth, customizable animations similar to AI chat interfaces.\n\n'
                'Features:\n'
                '• Multiple animation presets\n'
                '• Character or word-by-word streaming\n'
                '• Programmatic controls\n'
                '• Full markdown support\n'
                '• Tap to skip animation',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Close'),
                ),
              ],
            ),
          );
        },
        tooltip: 'About',
        child: const Icon(Icons.info),
      ),
    );
  }
}