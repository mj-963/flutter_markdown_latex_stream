import 'package:flutter/material.dart';
import 'package:latext/latext.dart';
import 'package:markdown/markdown.dart' as md;
import 'widget.dart';

/// A simple text builder that processes LaTeX in any text content
class LatexTextElementBuilder extends MarkdownElementBuilder {
  @override
  Widget? visitText(md.Text text, TextStyle? preferredStyle) {
    final content = text.textContent;

    // Always wrap text content in LaTexT to handle LaTeX expressions
    return LaTexT(
      laTeXCode: Text(
        content,
        style: preferredStyle,
      ),
    );
  }
}