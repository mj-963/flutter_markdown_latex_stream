// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

import '../shared/dropdown_menu.dart' as dropdown;
import '../shared/markdown_demo_widget.dart';

// ignore_for_file: public_member_api_docs

const String _notes = """
# Streaming Markdown Demo
---
The Streaming Markdown Demo shows how to display Markdown content with streaming animation, 
similar to AI chat interfaces like ChatGPT and Claude.

## Overview

This demo introduces `StreamingMarkdown` and `StreamingMarkdownScrollable` widgets that 
progressively reveal Markdown-formatted text with customizable animation effects.

The streaming functionality includes:
- **Character-by-character** or **word-by-word** streaming
- **Customizable animation speeds** and effects
- **Multiple animation presets** (ChatGPT, Claude, Typewriter, etc.)
- **Programmatic control** via StreamingMarkdownController
- **Full Markdown support** including tables, lists, and code blocks

## Features

### Animation Styles
- **ChatGPT Style**: Fast character-by-character with fade-in
- **Claude Style**: Smooth word-by-word with gentle fade
- **Typewriter**: Classic typewriter effect without fade
- **Custom**: Configurable speed and animation parameters

### Controls
- **Pause/Resume**: Control animation playback
- **Restart**: Reset animation from the beginning  
- **Skip**: Jump to complete text instantly
- **Tap to Skip**: Tap anywhere to skip to the end

### Configuration
The `StreamingConfig` class allows fine-tuning of animation parameters:
- `typingSpeed`: How fast characters/words appear
- `wordByWord`: Character vs word-based streaming
- `fadeInEnabled`: Enable fade-in animation
- `chunkSize`: Number of characters revealed per step

### Performance Optimizations
For large documents or when experiencing lag, use these optimization settings:
- `adaptiveBatching`: Auto-adjusts update frequency based on document size (default: true)
- `batchUpdateInterval`: Custom UI update interval (longer = better performance)
- `minTextThreshold`: Minimum characters to accumulate before updating UI

**Performance Tips:**
- For very large documents, use `batchUpdateInterval: Duration(milliseconds: 200)`
- Increase `minTextThreshold` to 20-30 for smoother rendering
- The `Performance Mode` preset is optimized for large documents
- `RepaintBoundary` is automatically applied to isolate repaints

## Usage

```dart
// Standard usage
StreamingMarkdown(
  data: markdownContent,
  config: StreamingConfig.chatGPT(),
  controller: myController,
  onComplete: () => print('Done!'),
)

// Performance-optimized for large documents
StreamingMarkdown(
  data: largeMarkdownDocument,
  config: StreamingConfig(
    typingSpeed: Duration(milliseconds: 5),
    chunkSize: 3,
    adaptiveBatching: true,  // Auto-adjusts for document size
    batchUpdateInterval: Duration(milliseconds: 200),
    minTextThreshold: 25,
  ),
)
```

The streaming widgets maintain full compatibility with the standard flutter_markdown API,
supporting all styling, syntax highlighting, and customization options.
""";

const String _data = r'''# Welcome to Streaming Markdown! 🚀

This is a **demonstration** of streaming markdown functionality, similar to what you see in AI chat interfaces like ChatGPT and Claude.

## Features with LaTeX Math

- ✅ **Character-by-character** streaming
- ✅ **Word-by-word** streaming
- ✅ **LaTeX mathematical expressions** like $E = mc^2$
- ✅ **Full Markdown support** including equations
- ✅ **Programmatic control**

## Mathematical Examples

Here's the famous quadratic formula: $x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}$

And some inline math: The area of a circle is $A = \pi r^2$ where $\pi \approx 3.14159$

## Display Math

A beautiful integral:

$$\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}$$

The summation formula:

$$\sum_{n=1}^{\infty} \frac{1}{n^2} = \frac{\pi^2}{6}$$

## Code Example

Here's how to use it:

```dart
StreamingMarkdown(
  data: "# Hello World\\n\\nThis is **streaming** with \$E=mc^2\$!",
  config: StreamingConfig.chatGPT(),
  onComplete: () => print('Animation complete!'),
)
```

### Lists with Math!

1. First item with **bold** text and $\alpha + \beta = \gamma$
2. Second item with *italic* text and $\sqrt{x^2 + y^2}$
3. Third item with `code` and the limit: $\lim_{x \to \infty} \frac{1}{x} = 0$

- Derivatives: $\frac{d}{dx}(x^n) = nx^{n-1}$
- Integrals: $\int x^n dx = \frac{x^{n+1}}{n+1} + C$
- Trigonometry: $\sin^2(\theta) + \cos^2(\theta) = 1$

> The Euler's identity is considered the most beautiful equation in mathematics: $e^{i\pi} + 1 = 0$

| Function | Derivative | Integral |
|----------|------------|----------|
| $x^2$ | $2x$ | $\frac{x^3}{3}$ |
| $\sin(x)$ | $\cos(x)$ | $-\cos(x)$ |
| $e^x$ | $e^x$ | $e^x$ |

---

**Try the different animation styles** to see how LaTeX equations stream! Watch as complex formulas like $\sum_{i=1}^n i = \frac{n(n+1)}{2}$ appear character by character.
''';

class StreamingMarkdownDemo extends StatefulWidget implements MarkdownDemoWidget {
  const StreamingMarkdownDemo({super.key});

  static const String routeName = '/streaming_markdown_demo';

  @override
  String get title => 'Streaming Markdown';

  @override
  String get description => 'Displays Markdown with streaming animation effects, '
      'similar to AI chat interfaces. Features multiple animation styles, '
      'programmatic controls, and full Markdown compatibility.';

  @override
  Future<String> get data async => _data;

  @override
  Future<String> get notes async => _notes;

  @override
  State<StreamingMarkdownDemo> createState() => _StreamingMarkdownDemoState();
}

class _StreamingMarkdownDemoState extends State<StreamingMarkdownDemo> {
  final StreamingMarkdownController _controller = StreamingMarkdownController();
  String _selectedConfig = 'ChatGPT Style';

  final Map<String, StreamingConfig> _configs = {
    'ChatGPT Style': const StreamingConfig.chatGPT(),
    'Claude Style': const StreamingConfig.claude(),
    'Typewriter': const StreamingConfig.typewriter(),
    'Very Fast': const StreamingConfig.veryFast(),
    'Performance Mode': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 5),
      wordByWord: false,
      chunkSize: 3,
      fadeInEnabled: false,
      // Performance optimizations:
      batchUpdateInterval: Duration(milliseconds: 200), // Longer interval = fewer rebuilds
      minTextThreshold: 25, // Accumulate more text before flushing
      adaptiveBatching: true, // Auto-adjust for large documents
    ),
    'Smooth (Adaptive)': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 15),
      wordByWord: false,
      chunkSize: 2,
      fadeInEnabled: true,
      fadeInDuration: Duration(milliseconds: 100),
      // Let adaptive batching handle performance
      adaptiveBatching: true, // Automatically adjusts for document size
      minTextThreshold: 10,
    ),
    'Custom Fast': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 10),
      wordByWord: false,
      fadeInEnabled: false,
      fadeInDuration: Duration(milliseconds: 100),
    ),
    'Custom Slow': const StreamingConfig(
      typingSpeed: Duration(milliseconds: 150),
      wordByWord: true,
      fadeInEnabled: false,
      fadeInDuration: Duration(milliseconds: 400),
    ),
    'Instant': const StreamingConfig.instant(),
  };

  StreamingConfig get _currentConfig => _configs[_selectedConfig]!;

  void _onConfigChanged(String configName) {
    if (configName != _selectedConfig) {
      setState(() {
        _selectedConfig = configName;
      });
      _controller.restart();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Control Panel
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(8),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    'Animation Style:',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: dropdown.DropdownMenu<String>(
                      items: {
                        for (String key in _configs.keys) key: key
                      },
                      initialValue: _selectedConfig,
                      label: '',
                      onChanged: (String? value) {
                        if (value != null) _onConfigChanged(value);
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              
              // Control Buttons and Progress
              Row(
                children: [
                  IconButton.outlined(
                    onPressed: () => _controller.restart(),
                    icon: const Icon(Icons.replay),
                    tooltip: 'Restart',
                  ),
                  const SizedBox(width: 8),
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return IconButton.outlined(
                        onPressed: _controller.isPaused
                            ? () => _controller.resume()
                            : () => _controller.pause(),
                        icon: Icon(
                          _controller.isPaused ? Icons.play_arrow : Icons.pause,
                        ),
                        tooltip: _controller.isPaused ? 'Resume' : 'Pause',
                      );
                    },
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    onPressed: () => _controller.skipToEnd(),
                    icon: const Icon(Icons.skip_next),
                    tooltip: 'Skip to End',
                  ),
                  
                  const Spacer(),
                  
                  // Progress indicator
                  AnimatedBuilder(
                    animation: _controller,
                    builder: (context, child) {
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '${(_controller.progress * 100).toInt()}%',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          const SizedBox(height: 4),
                          SizedBox(
                            width: 100,
                            child: LinearProgressIndicator(
                              value: _controller.progress,
                              backgroundColor: Colors.grey[300],
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 8),
              Text(
                'Tip: Tap the markdown content to skip to the end',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 1),

        // Streaming Markdown Content
        Expanded(
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                bottom: Radius.circular(8),
              ),
              border: Border.all(color: Colors.grey[300]!),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: RepaintBoundary(
                  child: MarkdownBody.streamLatex(
                    data: _data,
                    streamingConfig: _currentConfig,
                    streamingController: _controller,
                    onStreamingComplete: () {
                    if (mounted) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: const Text('Streaming animation completed!'),
                              duration: const Duration(seconds: 2),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          );
                        }
                      });
                    }
                  },
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context))
                        .copyWith(
                      blockquoteDecoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(4),
                        border: const Border(
                          left: BorderSide(
                            color: Colors.blue,
                            width: 4,
                          ),
                        ),
                      ),
                      codeblockDecoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(4),
                        border: Border.all(color: Colors.grey[300]!),
                      ),
                      tableBorder: TableBorder.all(color: Colors.grey[300]!),
                      tableHead: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}