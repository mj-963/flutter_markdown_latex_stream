// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:markdown/markdown.dart' as md;

import '../flutter_markdown.dart';

/// Controller for managing the streaming animation of markdown text.
class StreamingMarkdownController extends ChangeNotifier {
  /// The current state of the streaming animation.
  StreamingState _state = StreamingState.idle;
  StreamingState get state => _state;

  /// The current progress of the animation (0.0 to 1.0).
  double _progress = 0.0;
  double get progress => _progress;

  /// Whether the animation is paused.
  bool _isPaused = false;
  bool get isPaused => _isPaused;

  /// Pause the streaming animation.
  void pause() {
    _isPaused = true;
    notifyListeners();
  }

  /// Resume the streaming animation.
  void resume() {
    _isPaused = false;
    notifyListeners();
  }

  /// Skip to the end of the animation.
  void skipToEnd() {
    _state = StreamingState.completed;
    _progress = 1.0;
    notifyListeners();
  }

  /// Restart the animation from the beginning.
  void restart() {
    _state = StreamingState.idle;
    _progress = 0.0;
    _isPaused = false;
    notifyListeners();
  }

  void _updateState(StreamingState newState) {
    if (_state != newState) {
      _state = newState;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        notifyListeners();
      });
    }
  }

  void _updateProgress(double newProgress) {
    final clampedProgress = newProgress.clamp(0.0, 1.0);
    // Only update if the progress has changed significantly to avoid rapid notifications
    if ((_progress - clampedProgress).abs() > 0.01) {
      _progress = clampedProgress;
      // Don't notify listeners here to reduce rebuilds
      // Progress updates will be batched
    }
  }

  void _notifyProgressUpdate() {
    // Public method to trigger notification
    notifyListeners();
  }
}

/// The state of the streaming animation.
enum StreamingState {
  /// The animation has not started yet.
  idle,

  /// The animation is currently running.
  animating,

  /// The animation has completed.
  completed,
}

/// Configuration for streaming animation.
class StreamingConfig {
  const StreamingConfig({
    this.typingSpeed = const Duration(milliseconds: 50),
    this.wordByWord = false,
    this.chunkSize = 1,
    this.fadeInEnabled = false,
    this.fadeInDuration = const Duration(milliseconds: 300),
    this.fadeInCurve = Curves.easeOut,
    this.animationsEnabled = true,
    this.batchUpdateInterval,
    this.minTextThreshold = 10,
    this.adaptiveBatching = true,
  });

  /// The speed at which each character or word appears.
  final Duration typingSpeed;

  /// Whether to stream text word by word instead of character by character.
  final bool wordByWord;

  /// The number of characters to reveal at once when not in word-by-word mode.
  final int chunkSize;

  /// Whether to enable fade-in animation for each character.
  final bool fadeInEnabled;

  /// Duration of the fade-in animation.
  final Duration fadeInDuration;

  /// The curve to use for the fade-in animation.
  final Curve fadeInCurve;

  /// Whether animations are enabled. When false, text appears instantly.
  final bool animationsEnabled;

  /// Custom batch update interval for UI refreshes.
  /// If null, uses adaptive batching based on document size.
  /// Lower values = smoother but more resource-intensive.
  /// Higher values = better performance but less smooth.
  /// Recommended: 100-200ms for most cases.
  final Duration? batchUpdateInterval;

  /// Minimum number of characters to accumulate before flushing to UI.
  /// This prevents too-frequent updates for slow character reveals.
  /// Default is 10 characters.
  final int minTextThreshold;

  /// Whether to automatically adjust batch interval based on document size.
  /// When true, larger documents use longer intervals to reduce lag.
  /// Default is true.
  final bool adaptiveBatching;

  /// Creates a ChatGPT-style streaming configuration.
  const StreamingConfig.chatGPT()
      : typingSpeed = const Duration(milliseconds: 8),
        wordByWord = false,
        chunkSize = 2,
        fadeInEnabled = true,
        fadeInDuration = const Duration(milliseconds: 100),
        fadeInCurve = Curves.easeOut,
        animationsEnabled = true,
        batchUpdateInterval = null,
        minTextThreshold = 15,
        adaptiveBatching = true;

  /// Creates a Claude-style streaming configuration.
  const StreamingConfig.claude()
      : typingSpeed = const Duration(milliseconds: 40),
        wordByWord = true,
        chunkSize = 1,
        fadeInEnabled = true,
        fadeInDuration = const Duration(milliseconds: 120),
        fadeInCurve = Curves.easeInOut,
        animationsEnabled = true,
        batchUpdateInterval = null,
        minTextThreshold = 5,
        adaptiveBatching = true;

  /// Creates a typewriter-style streaming configuration.
  const StreamingConfig.typewriter()
      : typingSpeed = const Duration(milliseconds: 25),
        wordByWord = false,
        chunkSize = 1,
        fadeInEnabled = false,
        fadeInDuration = Duration.zero,
        fadeInCurve = Curves.linear,
        animationsEnabled = true,
        batchUpdateInterval = null,
        minTextThreshold = 10,
        adaptiveBatching = true;

  /// Creates a very fast streaming configuration.
  const StreamingConfig.veryFast()
      : typingSpeed = const Duration(milliseconds: 2),
        wordByWord = false,
        chunkSize = 5,
        fadeInEnabled = false,
        fadeInDuration = Duration.zero,
        fadeInCurve = Curves.linear,
        animationsEnabled = true,
        batchUpdateInterval = null,
        minTextThreshold = 20,
        adaptiveBatching = true;

  /// Creates an instant display configuration.
  const StreamingConfig.instant()
      : typingSpeed = Duration.zero,
        wordByWord = false,
        chunkSize = 1000,
        fadeInEnabled = false,
        fadeInDuration = Duration.zero,
        fadeInCurve = Curves.linear,
        animationsEnabled = false,
        batchUpdateInterval = Duration.zero,
        minTextThreshold = 0,
        adaptiveBatching = false;
}

/// Enhanced MarkdownBody with optional streaming animation.
///
/// This widget works exactly like MarkdownBody but adds optional streaming
/// animation capabilities. When no StreamingConfig is provided, it behaves
/// identically to the standard MarkdownBody widget.
///
/// The widget supports:
/// * Character-by-character or word-by-word streaming
/// * Customizable typing speed
/// * Full Markdown syntax support
/// * Programmatic control via [StreamingMarkdownController]
/// * Falls back to normal MarkdownBody when config is null
///
/// Example:
/// ```dart
/// // With streaming animation
/// MarkdownBody.stream(
///   data: '# Hello World\n\nThis is **streaming** markdown!',
///   streamingConfig: StreamingConfig.chatGPT(),
/// )
///
/// // Without animation (behaves like normal MarkdownBody)
/// MarkdownBody.stream(
///   data: '# Hello World\n\nThis is normal markdown!',
///   // streamingConfig: null (default)
/// )
/// ```
class StreamingMarkdown extends StatefulWidget {
  /// Creates a streaming markdown widget.
  const StreamingMarkdown({
    super.key,
    required this.data,
    this.config,
    this.controller,
    this.onComplete,
    this.selectable = false,
    this.styleSheet,
    this.styleSheetTheme = MarkdownStyleSheetBaseTheme.material,
    this.syntaxHighlighter,
    this.onSelectionChanged,
    this.onTapLink,
    this.onTapText,
    this.imageDirectory,
    this.blockSyntaxes,
    this.inlineSyntaxes,
    this.extensionSet,
    this.imageBuilder,
    this.sizedImageBuilder,
    this.checkboxBuilder,
    this.bulletBuilder,
    this.builders = const <String, MarkdownElementBuilder>{},
    this.paddingBuilders = const <String, MarkdownPaddingBuilder>{},
    this.fitContent = false,
    this.listItemCrossAxisAlignment =
        MarkdownListItemCrossAxisAlignment.baseline,
    this.softLineBreak = false,
    this.padding = const EdgeInsets.all(16.0),
    this.shrinkWrap = false,
  });

  /// The Markdown text to display with streaming animation.
  final String data;

  /// Configuration for the streaming animation. If null, no animation is applied.
  final StreamingConfig? config;

  /// Controller for programmatic control of the animation.
  final StreamingMarkdownController? controller;

  /// Callback when the streaming animation completes.
  final VoidCallback? onComplete;

  /// If true, the text is selectable.
  final bool selectable;

  /// The styles to use when displaying the Markdown.
  final MarkdownStyleSheet? styleSheet;

  /// Setting to specify base theme for MarkdownStyleSheet.
  final MarkdownStyleSheetBaseTheme? styleSheetTheme;

  /// The syntax highlighter used to color text in `pre` elements.
  final SyntaxHighlighter? syntaxHighlighter;

  /// Called when the user changes selection.
  final MarkdownOnSelectionChangedCallback? onSelectionChanged;

  /// Called when the user taps a link.
  final MarkdownTapLinkCallback? onTapLink;

  /// Default tap handler used when [selectable] is set to true.
  final VoidCallback? onTapText;

  /// The base directory holding images referenced by Img tags.
  final String? imageDirectory;

  /// Collection of custom block syntax types.
  final List<md.BlockSyntax>? blockSyntaxes;

  /// Collection of custom inline syntax types.
  final List<md.InlineSyntax>? inlineSyntaxes;

  /// Markdown syntax extension set.
  final md.ExtensionSet? extensionSet;

  /// Custom image builder.
  @Deprecated('Use sizedImageBuilder instead')
  final MarkdownImageBuilder? imageBuilder;

  /// Custom sized image builder.
  final MarkdownSizedImageBuilder? sizedImageBuilder;

  /// Custom checkbox builder.
  final MarkdownCheckboxBuilder? checkboxBuilder;

  /// Custom bullet builder.
  final MarkdownBulletBuilder? bulletBuilder;

  /// Custom element builders.
  final Map<String, MarkdownElementBuilder> builders;

  /// Custom padding builders.
  final Map<String, MarkdownPaddingBuilder> paddingBuilders;

  /// Whether to allow the widget to fit the child content.
  final bool fitContent;

  /// Controls the cross axis alignment for list items.
  final MarkdownListItemCrossAxisAlignment listItemCrossAxisAlignment;

  /// Whether to preserve soft line breaks.
  final bool softLineBreak;

  /// The amount of space by which to inset the children.
  final EdgeInsets padding;

  /// Whether the widget should shrink-wrap its contents.
  final bool shrinkWrap;

  @override
  State<StreamingMarkdown> createState() => _StreamingMarkdownState();
}

class _StreamingMarkdownState extends State<StreamingMarkdown>
    with SingleTickerProviderStateMixin, AutomaticKeepAliveClientMixin {
  late String _displayedText;
  Timer? _typingTimer;
  late AnimationController _fadeController;
  StreamSubscription<String>? _streamSubscription;
  int _currentIndex = 0;
  List<String> _textUnits = [];

  // Batch update timer to reduce rebuild frequency
  Timer? _batchUpdateTimer;
  String _pendingText = '';

  // Track animation state to prevent unnecessary restarts
  bool _hasAnimationCompleted = false;
  String? _lastAnimatedText;
  bool _isAnimating = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _displayedText = '';
    _fadeController = AnimationController(
      vsync: this,
      duration: widget.config!.fadeInDuration,
    );

    if (widget.controller != null) {
      widget.controller!.addListener(_handleControllerChange);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAnimation();
    });
  }

  @override
  void didUpdateWidget(StreamingMarkdown oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only restart animation if text actually changed or config changed significantly
    final textChanged = widget.data != oldWidget.data;
    final configChanged = widget.config != oldWidget.config;

    if (textChanged) {
      // Text changed - restart animation
      _hasAnimationCompleted = false;
      _lastAnimatedText = null;
      _restartAnimation();
    } else if (configChanged && !_hasAnimationCompleted) {
      // Config changed but animation hasn't completed yet - restart
      _restartAnimation();
    }
    // If only other properties changed (like styleSheet), don't restart animation
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _batchUpdateTimer?.cancel();
    _streamSubscription?.cancel();
    _fadeController.dispose();
    widget.controller?.removeListener(_handleControllerChange);
    _isAnimating = false;
    super.dispose();
  }

  void _initializeAnimation() {
    // If animation is already running or completed for this text, don't restart
    if ((_isAnimating || _hasAnimationCompleted) &&
        _lastAnimatedText == widget.data) {
      // If already completed, just ensure text is displayed
      if (_hasAnimationCompleted) {
        setState(() {
          _displayedText = widget.data;
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.controller?._updateState(StreamingState.completed);
          widget.controller?._updateProgress(1.0);
        });
      }
      // If animating, let it continue
      return;
    }

    // If no config is provided or animations are disabled, show text immediately
    if (widget.config == null || !widget.config!.animationsEnabled) {
      setState(() {
        _displayedText = widget.data;
      });
      _hasAnimationCompleted = true;
      _lastAnimatedText = widget.data;
      _isAnimating = false;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        widget.controller?._updateState(StreamingState.completed);
        widget.controller?._updateProgress(1.0);
        widget.onComplete?.call();
      });
      return;
    }

    // Only start if not already animating
    if (!_isAnimating) {
      // CRITICAL: Clear displayed text to prevent initial glitch
      setState(() {
        _displayedText = '';
      });
      _prepareTextUnits();
      _startAnimation();
    }
  }

  void _prepareTextUnits() {
    if (widget.config!.wordByWord) {
      // Split into words, preserving spaces and newlines
      _textUnits = [];
      final lines = widget.data.split('\n');
      for (int i = 0; i < lines.length; i++) {
        if (i > 0) {
          _textUnits.add('\n');
        }
        final words = lines[i].split(RegExp(r'(\s+)'));
        _textUnits.addAll(words.where((w) => w.isNotEmpty));
      }
    } else {
      // Split into characters
      _textUnits = widget.data.characters.toList();
    }
  }

  void _startAnimation() {
    _isAnimating = true;
    widget.controller?._updateState(StreamingState.animating);
    _currentIndex = 0;
    _displayedText = '';
    _pendingText = '';

    // Calculate adaptive batch interval based on document size
    final Duration batchInterval = _calculateBatchInterval();

    // Start batch update timer to reduce UI updates
    _batchUpdateTimer?.cancel();
    _batchUpdateTimer = Timer.periodic(
      batchInterval,
      (_) => _flushPendingText(),
    );

    _typingTimer = Timer.periodic(widget.config!.typingSpeed, (timer) {
      if (!mounted) {
        timer.cancel();
        _batchUpdateTimer?.cancel();
        _isAnimating = false;
        return;
      }

      if (widget.controller?.isPaused == true) {
        return;
      }

      if (_currentIndex >= _textUnits.length) {
        timer.cancel();
        _batchUpdateTimer?.cancel();
        _flushPendingText(); // Ensure all text is displayed
        _isAnimating = false;
        _hasAnimationCompleted = true;
        _lastAnimatedText = widget.data;
        widget.controller?._updateState(StreamingState.completed);
        widget.controller?._updateProgress(1.0);
        widget.onComplete?.call();
        return;
      }

      // Accumulate text instead of updating state immediately
      final endIndex = (_currentIndex + widget.config!.chunkSize)
          .clamp(0, _textUnits.length);
      for (int i = _currentIndex; i < endIndex; i++) {
        _pendingText += _textUnits[i];
      }
      _currentIndex = endIndex;

      // Update progress without triggering rebuild
      final progress = _currentIndex / _textUnits.length;
      widget.controller?._updateProgress(progress);
    });
  }

  /// Calculate the optimal batch update interval based on document size
  Duration _calculateBatchInterval() {
    final config = widget.config!;

    // Use custom interval if provided
    if (config.batchUpdateInterval != null) {
      return config.batchUpdateInterval!;
    }

    // Use adaptive batching if enabled
    if (config.adaptiveBatching) {
      final docLength = widget.data.length;

      // Adaptive interval based on document size:
      // - Small docs (<1000 chars): 100ms (10 FPS) - smooth
      // - Medium docs (1000-5000 chars): 150ms (~7 FPS) - balanced
      // - Large docs (5000-20000 chars): 200ms (5 FPS) - performance
      // - Very large docs (>20000 chars): 250ms (4 FPS) - best performance
      if (docLength < 1000) {
        return const Duration(milliseconds: 100);
      } else if (docLength < 5000) {
        return const Duration(milliseconds: 150);
      } else if (docLength < 20000) {
        return const Duration(milliseconds: 200);
      } else {
        return const Duration(milliseconds: 250);
      }
    }

    // Default fallback
    return const Duration(milliseconds: 100);
  }

  void _flushPendingText() {
    if (!mounted) return;

    final config = widget.config!;

    // Only flush if we have accumulated enough text (unless animation is completing)
    final shouldFlush = _pendingText.length >= config.minTextThreshold ||
        _currentIndex >= _textUnits.length;

    if (_pendingText.isNotEmpty && shouldFlush) {
      setState(() {
        _displayedText += _pendingText;
        _pendingText = '';
      });
      // Notify progress listeners in batch
      widget.controller?._notifyProgressUpdate();
    }
  }

  void _restartAnimation() {
    _typingTimer?.cancel();
    _batchUpdateTimer?.cancel();
    _isAnimating = false;
    setState(() {
      _displayedText = '';
      _pendingText = '';
      _currentIndex = 0;
    });
    _initializeAnimation();
  }

  void _handleControllerChange() {
    if (!mounted) return;

    final controller = widget.controller!;

    if (controller.state == StreamingState.completed &&
        _displayedText != widget.data) {
      // Skip to end
      _typingTimer?.cancel();
      _batchUpdateTimer?.cancel();
      _pendingText = '';
      setState(() {
        _displayedText = widget.data;
      });
      _hasAnimationCompleted = true;
      _lastAnimatedText = widget.data;
      widget.onComplete?.call();
    } else if (controller.state == StreamingState.idle &&
        _displayedText.isNotEmpty) {
      // Restart
      _restartAnimation();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    Widget markdownBody = MarkdownBody(
      data: _displayedText,
      selectable: widget.selectable,
      styleSheet: widget.styleSheet,
      styleSheetTheme: widget.styleSheetTheme,
      syntaxHighlighter: widget.syntaxHighlighter,
      onSelectionChanged: widget.onSelectionChanged,
      onTapLink: widget.onTapLink,
      onTapText: widget.onTapText,
      imageDirectory: widget.imageDirectory,
      blockSyntaxes: widget.blockSyntaxes,
      inlineSyntaxes: widget.inlineSyntaxes,
      extensionSet: widget.extensionSet,
      imageBuilder: widget.imageBuilder,
      sizedImageBuilder: widget.sizedImageBuilder,
      checkboxBuilder: widget.checkboxBuilder,
      bulletBuilder: widget.bulletBuilder,
      builders: widget.builders,
      paddingBuilders: widget.paddingBuilders,
      fitContent: widget.fitContent,
      listItemCrossAxisAlignment: widget.listItemCrossAxisAlignment,
      softLineBreak: widget.softLineBreak,
      shrinkWrap: widget.shrinkWrap,
    );

    // Wrap in RepaintBoundary to isolate repaints and improve performance
    // This prevents parent widgets from being repainted when only the markdown content changes
    markdownBody = RepaintBoundary(
      child: markdownBody,
    );

    return GestureDetector(
      onTap: () {
        if (widget.config != null &&
            widget.config!.animationsEnabled &&
            _displayedText != widget.data) {
          // Skip to end on tap
          _typingTimer?.cancel();
          setState(() {
            _displayedText = widget.data;
          });
          _hasAnimationCompleted = true;
          _lastAnimatedText = widget.data;
          widget.controller?._updateState(StreamingState.completed);
          widget.controller?._updateProgress(1.0);
          widget.onComplete?.call();
        }
      },
      child: Padding(
        padding: widget.padding,
        child: markdownBody,
      ),
    );
  }
}

/// @deprecated Use MarkdownBody.stream() instead.
/// A scrolling widget that displays Markdown with streaming animation.
@Deprecated('Use MarkdownBody.stream() instead')
class StreamingMarkdownScrollable extends StreamingMarkdown {
  /// Creates a scrolling streaming markdown widget.
  const StreamingMarkdownScrollable({
    super.key,
    required super.data,
    super.config,
    super.controller,
    super.onComplete,
    super.selectable,
    super.styleSheet,
    super.styleSheetTheme,
    super.syntaxHighlighter,
    super.onSelectionChanged,
    super.onTapLink,
    super.onTapText,
    super.imageDirectory,
    super.blockSyntaxes,
    super.inlineSyntaxes,
    super.extensionSet,
    super.imageBuilder,
    super.sizedImageBuilder,
    super.checkboxBuilder,
    super.bulletBuilder,
    super.builders,
    super.paddingBuilders,
    super.fitContent,
    super.listItemCrossAxisAlignment,
    super.softLineBreak,
    super.padding,
    this.scrollController,
    this.physics,
    super.shrinkWrap,
  });

  /// An object that can be used to control the scroll position.
  final ScrollController? scrollController;

  /// How the scroll view should respond to user input.
  final ScrollPhysics? physics;

  @override
  State<StreamingMarkdownScrollable> createState() =>
      _StreamingMarkdownScrollableState();
}

class _StreamingMarkdownScrollableState
    extends State<StreamingMarkdownScrollable>
    with SingleTickerProviderStateMixin {
  late String _displayedText;
  Timer? _typingTimer;
  late AnimationController _fadeController;
  int _currentIndex = 0;
  List<String> _textUnits = [];

  // Track animation state to prevent unnecessary restarts

  @override
  void initState() {
    super.initState();
    _displayedText = '';
    _fadeController = AnimationController(
      vsync: this,
      duration: widget.config!.fadeInDuration,
    );

    if (widget.controller != null) {
      widget.controller!.addListener(_handleControllerChange);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeAnimation();
    });
  }

  @override
  void didUpdateWidget(StreamingMarkdownScrollable oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.data != oldWidget.data || widget.config != oldWidget.config) {
      _restartAnimation();
    }
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _fadeController.dispose();
    widget.controller?.removeListener(_handleControllerChange);
    super.dispose();
  }

  void _initializeAnimation() {
    if (!widget.config!.animationsEnabled) {
      setState(() {
        _displayedText = widget.data;
      });
      widget.controller?._updateState(StreamingState.completed);
      widget.controller?._updateProgress(1.0);
      widget.onComplete?.call();
      return;
    }

    // CRITICAL: Clear displayed text to prevent initial glitch
    setState(() {
      _displayedText = '';
    });
    _prepareTextUnits();
    _startAnimation();
  }

  void _prepareTextUnits() {
    if (widget.config!.wordByWord) {
      _textUnits = [];
      final lines = widget.data.split('\n');
      for (int i = 0; i < lines.length; i++) {
        if (i > 0) {
          _textUnits.add('\n');
        }
        final words = lines[i].split(RegExp(r'(\s+)'));
        _textUnits.addAll(words.where((w) => w.isNotEmpty));
      }
    } else {
      _textUnits = widget.data.characters.toList();
    }
  }

  void _startAnimation() {
    widget.controller?._updateState(StreamingState.animating);
    _currentIndex = 0;
    _displayedText = '';

    _typingTimer = Timer.periodic(widget.config!.typingSpeed, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (widget.controller?.isPaused == true) {
        return;
      }

      if (_currentIndex >= _textUnits.length) {
        timer.cancel();
        widget.controller?._updateState(StreamingState.completed);
        widget.controller?._updateProgress(1.0);
        widget.onComplete?.call();
        return;
      }

      setState(() {
        final endIndex = (_currentIndex + widget.config!.chunkSize)
            .clamp(0, _textUnits.length);
        for (int i = _currentIndex; i < endIndex; i++) {
          _displayedText += _textUnits[i];
        }
        _currentIndex = endIndex;
      });

      // Update progress outside of setState
      final progress = _currentIndex / _textUnits.length;
      widget.controller?._updateProgress(progress);

      // Auto-scroll to bottom if needed
      if (widget.scrollController?.hasClients == true) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.scrollController!.hasClients) {
            widget.scrollController!.animateTo(
              widget.scrollController!.position.maxScrollExtent,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeOut,
            );
          }
        });
      }

      // Remove fade animation for now to avoid blinking
    });
  }

  void _restartAnimation() {
    _typingTimer?.cancel();
    setState(() {
      _displayedText = '';
      _currentIndex = 0;
    });
    _initializeAnimation();
  }

  void _handleControllerChange() {
    if (!mounted) return;

    final controller = widget.controller!;

    if (controller.state == StreamingState.completed &&
        _displayedText != widget.data) {
      _typingTimer?.cancel();
      setState(() {
        _displayedText = widget.data;
      });
      widget.onComplete?.call();
    } else if (controller.state == StreamingState.idle &&
        _displayedText.isNotEmpty) {
      _restartAnimation();
    }
  }

  @override
  Widget build(BuildContext context) {
    Widget markdownWidget = Markdown(
      data: _displayedText,
      selectable: widget.selectable,
      styleSheet: widget.styleSheet,
      styleSheetTheme: widget.styleSheetTheme,
      syntaxHighlighter: widget.syntaxHighlighter,
      onSelectionChanged: widget.onSelectionChanged,
      onTapLink: widget.onTapLink,
      onTapText: widget.onTapText,
      imageDirectory: widget.imageDirectory,
      blockSyntaxes: widget.blockSyntaxes,
      inlineSyntaxes: widget.inlineSyntaxes,
      extensionSet: widget.extensionSet,
      imageBuilder: widget.imageBuilder,
      sizedImageBuilder: widget.sizedImageBuilder,
      checkboxBuilder: widget.checkboxBuilder,
      bulletBuilder: widget.bulletBuilder,
      builders: widget.builders,
      paddingBuilders: widget.paddingBuilders,
      listItemCrossAxisAlignment: widget.listItemCrossAxisAlignment,
      softLineBreak: widget.softLineBreak,
      padding: widget.padding,
      controller: widget.scrollController,
      physics: widget.physics,
      shrinkWrap: widget.shrinkWrap,
    );

    return GestureDetector(
      onTap: () {
        if (widget.config!.animationsEnabled && _displayedText != widget.data) {
          _typingTimer?.cancel();
          setState(() {
            _displayedText = widget.data;
          });
          widget.controller?._updateState(StreamingState.completed);
          widget.controller?._updateProgress(1.0);
          widget.onComplete?.call();
        }
      },
      child: markdownWidget,
    );
  }
}
