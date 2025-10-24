import 'package:markdown/markdown.dart';

/// Simple LaTeX syntax that matches any line containing LaTeX patterns
class SimpleLatexBlockSyntax extends BlockSyntax {
  @override
  RegExp get pattern => RegExp(r'^\s*\$\$.*\$\$\s*$', multiLine: true);

  @override
  Node parse(BlockParser parser) {
    final content = parser.current.content.trim();
    // Remove the $$ delimiters and create a LaTeX element
    final latexContent = content.replaceAll(RegExp(r'^\s*\$\$|\$\$\s*$'), '').trim();

    final element = Element.text('latex', latexContent);
    element.attributes['MathStyle'] = 'display';
    parser.advance();

    return Element('p', [element]);
  }
}

/// Simple inline LaTeX syntax
class SimpleLatexInlineSyntax extends InlineSyntax {
  SimpleLatexInlineSyntax() : super(r'\$([^$]+)\$');

  @override
  bool onMatch(InlineParser parser, Match match) {
    final latexContent = match.group(1) ?? '';
    final element = Element.text('latex', latexContent);
    element.attributes['MathStyle'] = 'text';
    parser.addNode(element);
    return true;
  }
}