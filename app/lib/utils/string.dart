import 'package:faith_compass/utils/logger.dart';

/// Capitalizes the first character of a string.
///
/// If the string is empty, it returns the same string.
/// Otherwise, it converts the first character to uppercase and
/// concatenates it with the rest of the string.
String capitalize(String s) =>
    s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);

/// Strips Markdown syntax from text, leaving only raw content.
///
/// This function removes:
/// - Headers (#, ##, ###, etc.)
/// - Bold (** or __)
/// - Italic (* or _)
/// - Strikethrough (~~)
/// - Inline code (`)
/// - Code blocks (```)
/// - Blockquotes (>)
/// - Unordered lists (-, +, *)
/// - Ordered lists (1., 2., etc.)
/// - Links ([text](url))
/// - Images (![alt](url))
/// - Horizontal rules (---, ***, ___)
String stripMarkdown(String text) {
  AppLogger.info('--- Stripping markdown from text:');
  AppLogger.info(text);

  // Remove headers (# Header)
  var newText = text.replaceAll(RegExp(r'^\s*#{1,6}\s*', multiLine: true), '');

  // Remove bold (**bold** or __bold__)
  newText = newText.replaceAllMapped(RegExp(r'\*\*([^*]+)\*\*'), (m) => m[1]!);
  newText = newText.replaceAllMapped(RegExp(r'__([^_]+)__'), (m) => m[1]!);

  // Remove italic (*italic* or _italic_)
  newText = newText.replaceAllMapped(RegExp(r'\*([^*]+)\*'), (m) => m[1]!);
  newText = newText.replaceAllMapped(RegExp(r'_([^_]+)_'), (m) => m[1]!);

  // Remove strikethrough (~~strikethrough~~)
  newText = newText.replaceAllMapped(RegExp(r'~~([^~]+)~~'), (m) => m[1]!);

  // Remove inline code (`code`)
  newText = newText.replaceAllMapped(RegExp(r'`([^`]+)`'), (m) => m[1]!);

  // Remove code blocks (```code```)
  newText = newText.replaceAll(RegExp(r'```[\s\S]*?```'), '');

  // Remove blockquotes (> quote)
  newText = newText.replaceAll(RegExp(r'^\s*>\s*', multiLine: true), '');

  // Remove unordered list items (- item, + item, * item)
  newText = newText.replaceAll(RegExp(r'^\s*[-+*]\s+', multiLine: true), '');

  // Remove ordered list items (1. item)
  newText = newText.replaceAll(RegExp(r'^\s*\d+\.\s+', multiLine: true), '');

  // Remove links ([text](url))
  newText = newText.replaceAllMapped(
    RegExp(r'\[([^\]]+)\]\([^\)]+\)'),
    (m) => m[1]!,
  );

  // Remove images (![alt](url))
  newText = newText.replaceAll(RegExp(r'!\[([^\]]*)\]\([^\)]*\)'), '');

  // Remove horizontal rules (---, ***, ___)
  newText = newText.replaceAll(
    RegExp(r'^\s*[-*_]{3,}\s*', multiLine: true),
    '',
  );

  // Delete quotes
  newText = newText
      .replaceAll('"', '')
      .replaceAll("'", "")
      .replaceAll('&quot', '');

  // Replace colons and semicolons with space
  newText = newText.replaceAll(RegExp(r'[:;]'), ' ');

  // Collapse multiple consecutive spaces into a single space
  newText = newText.replaceAll(RegExp(r' +'), ' ');

  // Clean up extra whitespace
  newText = newText.replaceAll(RegExp(r'\n\s*\n\s*\n'), '\n\n');
  newText = newText.trim();

  AppLogger.info('--- Stripped text:');
  AppLogger.info(newText);

  return newText;
}
