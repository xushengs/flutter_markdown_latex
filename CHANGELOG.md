# Changelog

## 0.3.6

- Replaced discontinued `flutter_markdown` with `flutter_markdown_plus`.
- Removed unnecessary `library` name and the deprecated `material.dart` import in `lib`.

## 0.3.5

- Fixed inline LaTeX line wrapping by wrapping inline math in `Text.rich(WidgetSpan)` (#7).
- Fixed inline LaTeX recognition when not followed by a trailing space (#17).
- Updated documentation and example to preserve default GFM syntaxes so Markdown tables render properly (#14).
- Bumped `flutter_math_fork` to `^0.7.4` (#15) and widened `flutter_lints` constraint to `>=2.0.0 <7.0.0`.

## 0.3.4

- Updated inline latex rules

## 0.3.3

- Fixed issue with BlockSyntax handling of PHP code

## 0.3.2

- Bump flutter_markdown from 0.6.23 to 0.7.1 dependencies

## 0.3.1

- Fixed issue with inline LaTeX not rendering properly in OpenAI responses.
- Addressed problem with long LaTeX expressions exceeding screen width.

## 0.3.0

- Added support for text scaling using the textScaleFactor.
- Resolved issue with inline Latex display appearing on a new line within long text.

## 0.2.0

- Support for block delimiters '[]' and inline delimiters '()' in the responses returned by OpenAI.

## 0.1.4

- Update flutter_markdown to 0.6.18+3

## 0.1.3

- Update flutter_math_fork to 0.7.2

## 0.1.2

- Add LaTeX text style supports.

## 0.1.1

- Update package description.
- Update readme.

## 0.1.0

- Initial release.
