import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_math_fork/flutter_math.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:golden_toolkit/golden_toolkit.dart';
import 'package:markdown/markdown.dart' as md;

import 'package:flutter_markdown_latex/flutter_markdown_latex.dart';

import 'golden_diff_comparator.dart';

final snapshots = {
  'readme example': 'latex: \$c = \\pm\\sqrt{a^2 + b^2}\$',
  'inline latex': '''
This is inline latex: \$c = \\pm\\sqrt{a^2 + b^2}\$
''',
  'block latex': '''
This is block level latex:

\$\$
c = \\pm\\sqrt{a^2 + b^2}
\$\$
''',
  'inline latex more \$': '''
This is inline latex with displayMode: \$\$c = \\pm\\sqrt{a^2 + b^2}\$\$
''',
  'inline latex 3 \$': '''
This is not inline latex: \$\$\$c = \\pm\\sqrt{a^2 + b^2}\$\$\$
''',
//   'block latex more \$': '''
// This is not latex:

// \$\$\$
// c = \\pm\\sqrt{a^2 + b^2}
// \$\$\$
// ''',
//   'block latex 1 \$': '''
// This is block level latex:

// \$
// c = \\pm\\sqrt{a^2 + b^2}
// \$
// ''',
  'not latex': 'not latex \$300 \$400',
  'not latex at beginning': '\$300 \$400 not latex',
  'not latex at end': 'not latex 300\$ 400\$',
  'block latex with \$ inside': '''
\$\$
\\colorbox{aqua}{\$
\\frac{b}{2}\\sqrt{a^2-\\frac{b^2}{4}}
a\$}
\$\$
''',
  'inline latex with \$ inside':
      'this is inline latex: \$a\\raisebox{0.25em}{\$b\$}c\$',
  'inline latex with a question mark after': 'this is inline latex: \$x\$?',
  'inline latex with an exclamation mark after': 'this is inline latex: \$x\$!',
  'inline latex with a period after': 'this is inline latex: \$x\$.',
  'inline latex with a comma after': 'this is inline latex: \$x\$,',
  'inline latex with a colon after': 'this is inline latex: \$x\$:',
  'inline latex \$\$...\$':
      'this is not latex: \$\$a\\raisebox{0.25em}{\$b\$}c\$',
  'inline latex \$...\$\$':
      'this is not latex: \$a\\raisebox{0.25em}{\$b\$}c\$\$',
  'slash \$': 'must include space between latex and end delimiter: \$ \\\$ \$',
  'block slash \$': '''
this is block latex:

\$\$
\\\$\\\$
\$\$
''',
  'inline latex with newline': '''
this is not latex: \$
c = \\pm\\sqrt{a^2 + b^2}
\$
''',
  'multiple inline latex \$': '''
this is latex: **pi:** \$\\pi\$ **theta:** \$\\theta\$
''',
  'multiple inline latex \$\$': '''
this is latex: **pi:** \$\$\\pi\$\$ **theta:** \$\$\\theta\$\$
''',
  'multiple block latex \$': '''
# pi:

\$
\\pi
\$

# theta:

\$
\\theta
\$
''',
  'multiple block latex \$\$': '''
# pi:

\$\$
\\pi
\$\$

# theta:

\$\$
\\theta
\$\$
''',
  'OpenAI inline latex': '''
OpenAI inline latex \\( f(x) = \\sum_{i=0}^{n} \\frac{a_i}{1+x} \\)
''',
  'OpenAI block latex': '''
OpenAI block latex:

\\[ c = \\pm\\sqrt{a^2 + b^2} \\]
''',
};

void main() {
  group('Latex Rules', () {
    snapshots.forEach((key, value) {
      testWidgets(key, (tester) async {
        await loadAppFonts();
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              backgroundColor: Colors.white,
              body: MarkdownBody(
                selectable: true,
                data: value,
                builders: {
                  'latex': LatexElementBuilder(),
                },
                extensionSet: md.ExtensionSet(
                  [LatexBlockSyntax()],
                  [LatexInlineSyntax()],
                ),
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(
                      fontSize: 16, fontFamily: 'FlutterTest', height: 1),
                ),
              ),
            ),
          ),
        );

        final testUrl = (goldenFileComparator as LocalFileComparator).basedir;
        goldenFileComparator = GoldenDiffComparator(
          // flutter_test's LocalFileComparator expects the test's URI to be passed
          // as an argument, but it only uses it to parse the baseDir in order to
          // obtain the directory where the golden tests will be placed.
          // As such, we use the default `testUrl`, which is only the `baseDir` and
          // append a generically named `test.dart` so that the `baseDir` is
          // properly extracted.
          Uri.parse('$testUrl/test.dart'),
          tolerance: 0.05,
        );

        await expectLater(
          find.byType(MarkdownBody),
          matchesGoldenFile('goldens/$key.png'),
        );
      });
    });
  });

  group('Inline LaTeX wrapping (Issue #7)', () {
    for (final selectable in [false, true]) {
      testWidgets(
        'merges inline LaTeX with long surrounding text (selectable: $selectable)',
        (tester) async {
          const data =
              r'Extra words for testing. This is inline latex: $f(x) = \sum_{i=0}^{n} \frac{a_i}{1+x}$ and more trailing text that should wrap naturally word by word.';

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 320,
                  child: MarkdownBody(
                    selectable: selectable,
                    data: data,
                    builders: {
                      'latex': LatexElementBuilder(),
                    },
                    extensionSet: md.ExtensionSet(
                      [LatexBlockSyntax()],
                      [LatexInlineSyntax()],
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);

          // All inline segments (preceding text, LaTeX WidgetSpan, trailing text)
          // must be merged into a single child inside the paragraph Wrap so text
          // wraps naturally instead of breaking onto a new line.
          final wrap = tester.widget<Wrap>(find.byType(Wrap));
          expect(wrap.children.length, 1);
          if (selectable) {
            expect(wrap.children.single, isA<SelectableText>());
          } else {
            expect(wrap.children.single, isA<Text>());
          }

          // The inline formula should stay inline after preceding text rather
          // than being forced to x == 0 on a brand new line.
          final scrollViewRect =
              tester.getRect(find.byType(SingleChildScrollView));
          expect(scrollViewRect.left, greaterThan(0));
        },
      );

      testWidgets(
        'long inline LaTeX scrolls horizontally without overflow (selectable: $selectable)',
        (tester) async {
          const data =
              r'Formula: $a_1 + a_2 + a_3 + a_4 + a_5 + a_6 + a_7 + a_8 + a_9 + a_{10} + a_{11} + a_{12}$ end.';

          await tester.pumpWidget(
            MaterialApp(
              home: Scaffold(
                body: SizedBox(
                  width: 200,
                  child: MarkdownBody(
                    selectable: selectable,
                    data: data,
                    builders: {
                      'latex': LatexElementBuilder(),
                    },
                    extensionSet: md.ExtensionSet(
                      [LatexBlockSyntax()],
                      [LatexInlineSyntax()],
                    ),
                  ),
                ),
              ),
            ),
          );

          expect(tester.takeException(), isNull);

          final scrollViewFinder = find.byType(SingleChildScrollView);
          expect(scrollViewFinder, findsOneWidget);
          final scrollView =
              tester.widget<SingleChildScrollView>(scrollViewFinder);
          expect(scrollView.scrollDirection, Axis.horizontal);
          expect(
              tester.getSize(scrollViewFinder).width, lessThanOrEqualTo(200));
        },
      );
    }

    testWidgets('block LaTeX renders directly as horizontal scroll view',
        (tester) async {
      const data = '''
\$\$
c = \\pm\\sqrt{a^2 + b^2}
\$\$
''';

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: data,
              builders: {
                'latex': LatexElementBuilder(),
              },
              extensionSet: md.ExtensionSet(
                [LatexBlockSyntax()],
                [LatexInlineSyntax()],
              ),
            ),
          ),
        ),
      );

      expect(tester.takeException(), isNull);
      final wrap = tester.widget<Wrap>(find.byType(Wrap));
      expect(wrap.children.single, isA<SingleChildScrollView>());
    });
  });

  group('Markdown tables with LaTeX (Issue #14)', () {
    const tableMarkdown = r'''
| Name | Formula |
| --- | --- |
| Quadratic | $x = \frac{-b \pm \sqrt{b^2 - 4ac}}{2a}$ |
| Euler | $e^{i\pi} + 1 = 0$ |
''';

    testWidgets(
      'renders tables and inline LaTeX when using blockSyntaxes/inlineSyntaxes',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MarkdownBody(
                data: tableMarkdown,
                builders: {
                  'latex': LatexElementBuilder(),
                },
                blockSyntaxes: [LatexBlockSyntax()],
                inlineSyntaxes: [LatexInlineSyntax()],
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(Table), findsOneWidget);
        expect(find.byType(Math), findsNWidgets(2));
      },
    );

    testWidgets(
      'renders tables and inline LaTeX when combining with gitHubFlavored ExtensionSet',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: MarkdownBody(
                data: tableMarkdown,
                builders: {
                  'latex': LatexElementBuilder(),
                },
                extensionSet: md.ExtensionSet(
                  [
                    LatexBlockSyntax(),
                    ...md.ExtensionSet.gitHubFlavored.blockSyntaxes,
                  ],
                  [
                    LatexInlineSyntax(),
                    ...md.ExtensionSet.gitHubFlavored.inlineSyntaxes,
                  ],
                ),
              ),
            ),
          ),
        );

        expect(tester.takeException(), isNull);
        expect(find.byType(Table), findsOneWidget);
        expect(find.byType(Math), findsNWidgets(2));
      },
    );
  });

  group('Inline LaTeX without trailing space (Issue #17)', () {
    Future<void> pumpMarkdown(WidgetTester tester, String data) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MarkdownBody(
              data: data,
              builders: {
                'latex': LatexElementBuilder(),
              },
              extensionSet: md.ExtensionSet(
                [LatexBlockSyntax()],
                [LatexInlineSyntax()],
              ),
            ),
          ),
        ),
      );
    }

    testWidgets('recognizes inline LaTeX followed by Japanese characters',
        (tester) async {
      await pumpMarkdown(tester, r'$a$は1です。');
      expect(tester.takeException(), isNull);
      expect(find.byType(Math), findsOneWidget);
    });

    testWidgets('recognizes multiple inline LaTeX in CJK text without spaces',
        (tester) async {
      await pumpMarkdown(tester, r'$a$等于$b$。');
      expect(tester.takeException(), isNull);
      expect(find.byType(Math), findsNWidgets(2));
    });

    testWidgets('recognizes inline LaTeX inside parentheses and emphasis',
        (tester) async {
      await pumpMarkdown(tester, r'($a$) and **$b$** and $c$;');
      expect(tester.takeException(), isNull);
      expect(find.byType(Math), findsNWidgets(3));
    });

    testWidgets('does not misparse currency values as inline LaTeX',
        (tester) async {
      await pumpMarkdown(tester, r'not latex $300 $400');
      expect(tester.takeException(), isNull);
      expect(find.byType(Math), findsNothing);
    });

    testWidgets('preserves nested \$ inside inline LaTeX command',
        (tester) async {
      await pumpMarkdown(
          tester, r'this is inline latex: $a\raisebox{0.25em}{$b$}c$');
      expect(tester.takeException(), isNull);
      expect(find.byType(Math), findsOneWidget);
    });
  });
}
