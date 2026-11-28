class SubtitleCue {
  final int startMs;
  final int endMs;
  final String text;

  const SubtitleCue({
    required this.startMs,
    required this.endMs,
    required this.text,
  });
}

/// Parses `.srt` and `.vtt` subtitle files and resolves active cues by playback position.
class SrtSubtitleService {
  static List<SubtitleCue> parse(String rawContent) {
    final normalized = rawContent
        .replaceAll('\uFEFF', '')
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();
    if (normalized.isEmpty) return const [];

    final blocks = normalized.split(RegExp(r'\n{2,}'));
    final cues = <SubtitleCue>[];

    final timeRegex = RegExp(
      r'((?:\d{1,2}:)?\d{2}:\d{2}[,.]\d{3})\s*-->\s*((?:\d{1,2}:)?\d{2}:\d{2}[,.]\d{3})',
    );

    for (final block in blocks) {
      final lines = block.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();
      if (lines.isEmpty) continue;
      if (lines.first.toUpperCase().startsWith('WEBVTT')) continue;

      var timeIdx = -1;
      RegExpMatch? match;
      for (var i = 0; i < lines.length; i++) {
        final m = timeRegex.firstMatch(lines[i]);
        if (m != null) {
          timeIdx = i;
          match = m;
          break;
        }
      }
      if (timeIdx < 0 || match == null) continue;

      final startMs = _parseTimestampMs(match.group(1)!);
      final endMs = _parseTimestampMs(match.group(2)!);
      if (startMs == null || endMs == null || endMs < startMs) continue;

      final textLines = lines.sublist(timeIdx + 1);
      if (textLines.isEmpty) continue;
      final cleanText = textLines
          .join('\n')
          .replaceAll(RegExp(r'<[^>]+>'), '')
          .trim();
      if (cleanText.isEmpty) continue;

      cues.add(SubtitleCue(startMs: startMs, endMs: endMs, text: cleanText));
    }

    cues.sort((a, b) => a.startMs.compareTo(b.startMs));
    return cues;
  }

  static String? cueAt(List<SubtitleCue> cues, Duration position) {
    if (cues.isEmpty) return null;
    final ms = position.inMilliseconds;
    for (final c in cues) {
      if (ms >= c.startMs && ms <= c.endMs) {
        return c.text;
      }
      if (c.startMs > ms) break;
    }
    return null;
  }

  static int? _parseTimestampMs(String raw) {
    final clean = raw.trim().replaceAll(',', '.');
    final parts = clean.split(':');
    if (parts.length < 2 || parts.length > 3) return null;

    var hours = 0;
    var minutes = 0;
    var secPart = '';
    if (parts.length == 3) {
      hours = int.tryParse(parts[0]) ?? -1;
      minutes = int.tryParse(parts[1]) ?? -1;
      secPart = parts[2];
    } else {
      minutes = int.tryParse(parts[0]) ?? -1;
      secPart = parts[1];
    }
    final secPieces = secPart.split('.');
    if (secPieces.length != 2) return null;
    final seconds = int.tryParse(secPieces[0]) ?? -1;
    final millis = int.tryParse(secPieces[1].padRight(3, '0').substring(0, 3)) ?? -1;

    if (hours < 0 || minutes < 0 || seconds < 0 || millis < 0) return null;
    return (((hours * 60 + minutes) * 60) + seconds) * 1000 + millis;
  }
}
