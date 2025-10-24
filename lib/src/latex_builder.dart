import 'package:flutter/material.dart';
import 'package:latext/latext.dart';
import 'package:markdown/markdown.dart' as md;
import 'widget.dart';

/// Element builder for rendering LaTeX expressions using latext
class LatexElementBuilder extends MarkdownElementBuilder {
  /// Creates a LaTeX element builder
  LatexElementBuilder({
    this.textStyle,
    this.displayTextStyle,
    this.errorColor,
    this.errorFallback = true,
  });

  /// The text style to apply to inline LaTeX expressions
  final TextStyle? textStyle;

  /// The text style to apply to display (block) LaTeX expressions
  final TextStyle? displayTextStyle;

  /// The color to use for error messages
  final Color? errorColor;

  /// Whether to show original LaTeX code when rendering fails
  final bool errorFallback;

  @override
  Widget visitElementAfterWithContext(
    BuildContext context,
    md.Element element,
    TextStyle? preferredStyle,
    TextStyle? parentStyle,
  ) {
    final String latexCode = element.textContent;
    if (latexCode.isEmpty) {
      return const SizedBox.shrink();
    }

    // Determine if this is inline or display math
    final bool isDisplayMath = element.attributes['MathStyle'] == 'display';

    try {
      // Use the appropriate text style
      final effectiveStyle = isDisplayMath
          ? (displayTextStyle ?? preferredStyle ?? parentStyle)
          : (textStyle ?? preferredStyle ?? parentStyle);

      // Create LaTexT widget with proper delimiters
      final String formattedLatex = isDisplayMath
          ? '\$\$${latexCode.trim()}\$\$'
          : '\$${latexCode.trim()}\$';

      Widget texWidget = LaTexT(
        laTeXCode: Text(
          formattedLatex,
          style: effectiveStyle,
        ),
        equationStyle: effectiveStyle,
        onErrorFallback: errorFallback
            ? (text) {
                // Return plain text widget when LaTeX parsing fails
                return Text(
                  text,
                  style: effectiveStyle,
                );
              }
            : null,
      );

      // For display math, center and add padding
      if (isDisplayMath) {
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 8.0),
          child: Center(child: texWidget),
        );
      }

      // For inline math, return as-is
      return texWidget;
    } catch (e) {
      // Handle LaTeX rendering errors
      if (errorFallback) {
        return _buildErrorFallback(
          context,
          latexCode,
          preferredStyle ?? parentStyle,
          isDisplayMath,
        );
      } else {
        return _buildErrorMessage(context, e.toString());
      }
    }
  }


  /// Builds a fallback widget when LaTeX rendering fails
  Widget _buildErrorFallback(
    BuildContext context,
    String latexCode,
    TextStyle? textStyle,
    bool isDisplayMath,
  ) {
    final errorStyle = textStyle?.copyWith(
      fontFamily: 'monospace',
      color: errorColor ?? Colors.red.shade700,
      backgroundColor: Colors.red.shade50,
    ) ?? TextStyle(
      fontFamily: 'monospace',
      color: errorColor ?? Colors.red.shade700,
      backgroundColor: Colors.red.shade50,
    );

    Widget textWidget = Text(
      latexCode,
      style: errorStyle,
    );

    if (isDisplayMath) {
      textWidget = Container(
        padding: const EdgeInsets.all(8.0),
        margin: const EdgeInsets.symmetric(vertical: 4.0),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          border: Border.all(color: Colors.red.shade200),
          borderRadius: BorderRadius.circular(4.0),
        ),
        child: Center(child: textWidget),
      );
      // Return with full width for display math errors
      return SizedBox(
        width: double.infinity,
        child: textWidget,
      );
    } else {
      textWidget = Container(
        padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(2.0),
        ),
        child: textWidget,
      );
    }

    return textWidget;
  }

  /// Builds an error message widget
  Widget _buildErrorMessage(BuildContext context, String error) {
    return Container(
      padding: const EdgeInsets.all(8.0),
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        border: Border.all(color: Colors.red.shade300),
        borderRadius: BorderRadius.circular(4.0),
      ),
      child: Text(
        'LaTeX Error: $error',
        style: TextStyle(
          color: errorColor ?? Colors.red.shade700,
          fontSize: 12.0,
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}