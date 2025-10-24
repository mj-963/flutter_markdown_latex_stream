import 'package:markdown/markdown.dart';

/// InlineSyntax for parsing LaTeX expressions
class LatexInlineSyntax extends InlineSyntax {
  LatexInlineSyntax() : super(r'\$([^$\n]+)\$|\\\(([^)]+)\\\)');

  @override
  bool onMatch(InlineParser parser, Match match) {
    String equation = '';
    String mathStyle = 'text';

    // Determine which pattern matched and extract content
    if (match.group(1) != null) {
      // $...$ pattern
      equation = match.group(1)!;
    } else if (match.group(2) != null) {
      // \(...\) pattern
      equation = match.group(2)!;
    }

    if (equation.isNotEmpty) {
      // Create a LaTeX element
      final element = Element.text('latex', equation);
      element.attributes['MathStyle'] = mathStyle;
      parser.addNode(element);
      return true;
    }

    return false;
  }
}

/// BlockSyntax for parsing block-level LaTeX expressions
class LatexBlockSyntax extends BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^\s*(?:\$\$|\\\[)');

  @override
  Node parse(BlockParser parser) {
    final startLine = parser.current.content.trim();
    final isDoubleDollar = startLine.startsWith('\$\$');

    final lines = <String>[];
    String? firstLineContent;

    // Extract content from the first line
    if (isDoubleDollar) {
      final match = RegExp(r'^\s*\$\$(.*?)\$\$\s*$').firstMatch(startLine);
      if (match != null) {
        // Single line $$ equation $$
        final content = match.group(1)?.trim() ?? '';
        final textElement = Element.text('latex', content);
        textElement.attributes['MathStyle'] = 'display';
        parser.advance();
        return Element('p', [textElement]);
      } else {
        // Multi-line starting with $$
        final match2 = RegExp(r'^\s*\$\$(.*)').firstMatch(startLine);
        firstLineContent = match2?.group(1)?.trim();
      }
    } else {
      // Starting with \[
      final match = RegExp(r'^\s*\\\[(.*)').firstMatch(startLine);
      firstLineContent = match?.group(1)?.trim();
    }

    if (firstLineContent != null && firstLineContent.isNotEmpty) {
      lines.add(firstLineContent);
    }

    parser.advance();

    // Continue reading until we find the end delimiter
    while (!parser.isDone) {
      final line = parser.current.content;

      // Check for end delimiter
      bool foundEnd = false;
      String? lastLineContent;

      if (isDoubleDollar && line.contains('\$\$')) {
        final match = RegExp(r'^(.*?)\$\$\s*$').firstMatch(line);
        if (match != null) {
          lastLineContent = match.group(1)?.trim();
          foundEnd = true;
        }
      } else if (!isDoubleDollar && line.contains(r'\]')) {
        final match = RegExp(r'^(.*?)\\\]\s*$').firstMatch(line);
        if (match != null) {
          lastLineContent = match.group(1)?.trim();
          foundEnd = true;
        }
      }

      if (foundEnd) {
        if (lastLineContent != null && lastLineContent.isNotEmpty) {
          lines.add(lastLineContent);
        }
        parser.advance();
        break;
      } else {
        lines.add(line);
      }

      parser.advance();
    }

    final content = lines.join('\n').trim();
    final textElement = Element.text('latex', content);
    textElement.attributes['MathStyle'] = 'display';

    return Element('p', [textElement]);
  }
}