import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LaTeX Test',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const LaTeXTestPage(),
    );
  }
}

class LaTeXTestPage extends StatelessWidget {
  const LaTeXTestPage({super.key});

  static const String testData = r'''
# LaTeX Test

## Inline Math
Here's inline math: $E = mc^2$ and $\pi \approx 3.14159$

## Display Math
$$\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}$$

## More Examples
Fractions: $\frac{a}{b}$ and roots: $\sqrt{x^2 + y^2}$

Greek letters: $\alpha, \beta, \gamma, \delta$
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('LaTeX Test'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: MarkdownBody.latex(
          data: testData,
          shrinkWrap: true,
        ),
      ),
    );
  }
}