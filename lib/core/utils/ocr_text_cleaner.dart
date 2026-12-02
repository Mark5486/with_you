abstract final class OcrTextCleaner {
  static const String _sentenceEnders = '.!؟?…:؛';

  static final RegExp _straySymbols = RegExp(r'[|~`^_\\©®™§]');

  static final RegExp _multiSpaces = RegExp(r'[^\S\n]+');

  static final RegExp _multiNewlines = RegExp(r'\n{3,}');

  static final RegExp _symbolOnlyLine = RegExp(
    r'^[^\p{L}\p{N}]+$',
    unicode: true,
  );

  static String clean(String raw) {
    if (raw.trim().isEmpty) return '';

    final lines = raw.split('\n');

    final keptLines = <String>[];

    for (final line in lines) {
      final original = line.trim();

      if (original.isNotEmpty && _symbolOnlyLine.hasMatch(original)) continue;

      var cleaned = line.replaceAll(_straySymbols, ' ');
      cleaned = cleaned.replaceAll(_multiSpaces, ' ').trim();

      keptLines.add(cleaned);
    }

    final paragraphs = <String>[];
    final current = StringBuffer();

    for (final line in keptLines) {
      if (line.isEmpty) {
        if (current.isNotEmpty) {
          paragraphs.add(current.toString());
          current.clear();
        }
        continue;
      }

      if (current.isEmpty) {
        current.write(line);
        continue;
      }

      final text = current.toString();
      final endsSentence =
          text.isNotEmpty && _sentenceEnders.contains(text[text.length - 1]);

      current
        ..write(endsSentence ? '\n' : ' ')
        ..write(line);
    }

    if (current.isNotEmpty) paragraphs.add(current.toString());

    return paragraphs.join('\n\n').replaceAll(_multiNewlines, '\n\n').trim();
  }
}
