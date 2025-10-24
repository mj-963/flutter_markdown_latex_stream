// Copyright 2013 The Flutter Authors. All rights reserved.
// Use of this source code is governed by a BSD-style license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import '../shared/markdown_demo_widget.dart';

const String _latexData = r'''
# LaTeX Support Demo

## Inline Math
Here's some inline math: $E = mc^2$ and $\pi = 3.14159...$

You can also use parentheses: \(x^2 + y^2 = z^2\)

## Display Math
Here's a centered equation:

$$\int_{-\infty}^{\infty} e^{-x^2} dx = \sqrt{\pi}$$

Block equations with square brackets:
\[
\sum_{n=1}^{\infty} \frac{1}{n^2} = \frac{\pi^2}{6}
\]

## Advanced Math
More complex expressions:
- Summations: $\sum_{i=1}^n i = \frac{n(n+1)}{2}$
- Integrals: $\int_0^1 x^2 dx = \frac{1}{3}$

## Complex Math
Fractions: $\frac{a}{b} = \frac{c}{d}$ and $\frac{x^2 + 1}{x - 1}$

Exponents and subscripts: $x^{2n+1}$ and $H_2O$ and $E = mc^2$

Roots: $\sqrt{x}$ and $\sqrt[3]{8} = 2$ and $\sqrt{x^2 + y^2}$

Greek letters: $\alpha, \beta, \gamma, \delta, \pi, \sigma, \Omega$

Symbols: $\leq, \geq, \neq, \approx, \infty, \pm, \times, \div$

Calculus: $\int_0^1 x dx = \frac{1}{2}$ and $\sum_{i=1}^n i = \frac{n(n+1)}{2}$

Matrices:

$$\begin{pmatrix}
a & b \\
c & d
\end{pmatrix}$$

Multi-line display math:
$$
f(x) = \begin{cases}
x^2 & \text{if } x \geq 0 \\
-x^2 & \text{if } x < 0
\end{cases}
$$

Mixed text and math: The quadratic formula $x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}$ solves $ax^2 + bx + c = 0$.

Single line display: $$E = mc^2$$
''';

class LatexDemo extends StatelessWidget implements MarkdownDemoWidget {
  const LatexDemo({Key? key}) : super(key: key);

  static const String _title = 'LaTeX Support Demo';
  static const String _description =
      'Demonstrates rendering mathematical expressions and chemical formulas using LaTeX syntax with flutter_math_fork integration.';

  @override
  String get title => _title;

  @override
  String get description => _description;

  @override
  Future<String> get data async => _latexData;

  @override
  Future<String> get notes async => '''
# LaTeX Support

This demo showcases LaTeX mathematical expression rendering integrated with Flutter Markdown.

## Supported LaTeX Formats

### Inline Math
- `\$equation\$` - Dollar signs
- `\\(equation\\)` - Parentheses
- `( equation )` - Spaced parentheses

### Display Math
- `\$\$equation\$\$` - Double dollar signs
- `\\[equation\\]` - Square brackets
- `[ equation ]` - Spaced square brackets

### Chemistry & Units
- `\\ce{formula}` - Chemical formulas
- `\\pu{unit}` - Physical units

## Features

- **Static Rendering**: Instant display of LaTeX expressions
- **Streaming Animation**: Smooth character-by-character animation with LaTeX
- **Error Handling**: Fallback to raw LaTeX when rendering fails
- **Customization**: Adjustable styles, colors, and scaling

## Implementation

Uses `flutter_tex` package for LaTeX rendering with custom syntax parsers that integrate seamlessly with markdown parsing.

### Supported LaTeX Features
- Fractions: `\\frac{a}{b}`
- Exponents/Subscripts: `x^2`, `H_2O`
- Roots: `\\sqrt{x}`, `\\sqrt[n]{x}`
- Greek letters: `\\alpha`, `\\beta`, `\\pi`
- Integrals/Sums: `\\int_a^b`, `\\sum_{i=1}^n`
- Symbols: `\\leq`, `\\geq`, `\\pm`, `\\infty`
- Chemistry: `\\ce{H2O}`, `\\pu{unit}`

### Features
- **Matrix support**: `\\begin{matrix}`, `\\begin{pmatrix}` now work!
- **Multi-line equations**: `\\[...\\]` block syntax supported
- **MathJax/KaTeX rendering**: More complete LaTeX support than flutter_math_fork
- **Error handling**: Fallback shows raw LaTeX when rendering fails

This demo shows static LaTeX rendering. For streaming LaTeX, use `MarkdownBody.streamLatex()` in your own app.
  ''';

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: MarkdownBody.latex(
        data: _latexData,
      ),
    );
  }
}