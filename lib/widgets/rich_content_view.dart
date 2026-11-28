import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Renders both HTML (e.g. from Quill WYSIWYG) and Markdown (e.g. from GitHub Releases)
/// into styled Flutter widgets without external package dependencies.
class RichContentView extends StatelessWidget {
  final String content;
  final TextStyle? baseStyle;

  const RichContentView({
    super.key,
    required this.content,
    this.baseStyle,
  });

  /// Converts HTML/Markdown into clean readable plain text for compact 1-2 line previews.
  static String toPlainSummary(String raw) {
    if (raw.trim().isEmpty) return '';
    var text = raw;
    // Strip script/style blocks completely
    text = text.replaceAll(
      RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
      ' ',
    );
    // Replace block breaks / list items with readable separators
    text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    text = text.replaceAll(RegExp(r'</(p|div|li|h[1-6]|blockquote)>', caseSensitive: false), '\n');
    text = text.replaceAll(RegExp(r'<li\b[^>]*>', caseSensitive: false), '• ');
    // Strip remaining HTML tags
    text = text.replaceAll(RegExp(r'<[^>]+>'), '');
    text = decodeHtmlEntities(text);
    // Strip common Markdown syntax
    text = text.replaceAll(RegExp(r'^#{1,6}\s+', multiLine: true), '');
    text = text.replaceAllMapped(
      RegExp(r'\[([^\]]+)\]\(([^)]+)\)'),
      (m) => m.group(1) ?? '',
    );
    text = text.replaceAll(RegExp(r'(\*\*|__|\*|_|~~|`)'), '');
    return text
        .replaceAll(RegExp(r'[ \t]+'), ' ')
        .replaceAll(RegExp(r'\n{2,}'), '\n')
        .trim();
  }

  static String decodeHtmlEntities(String input) {
    return input
        .replaceAll('&nbsp;', ' ')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&#x27;', "'");
  }

  /// Normalizes simple HTML blocks into Markdown-like lines so both HTML and MD
  /// share one clean, predictable block + inline renderer.
  static List<_RichBlock> parseBlocks(String raw) {
    var src = raw.replaceAll('\r\n', '\n').replaceAll('\r', '\n').trim();
    if (src.isEmpty) return const [];

    // Strip script/style blocks for safety
    src = src.replaceAll(
      RegExp(r'<(script|style)\b[^>]*>[\s\S]*?</\1>', caseSensitive: false),
      '',
    );

    final looksLikeHtml = RegExp(
      r'<(p|br|b|strong|i|em|u|s|ul|ol|li|h[1-6]|blockquote|pre|code|div|a)\b',
      caseSensitive: false,
    ).hasMatch(src);

    if (looksLikeHtml) {
      src = _htmlToRichLines(src);
    }

    final lines = src.split('\n');
    final blocks = <_RichBlock>[];
    var olCounter = 1;

    for (final rawLine in lines) {
      final line = rawLine.trimRight();
      final trimmed = line.trim();
      if (trimmed.isEmpty) {
        olCounter = 1;
        continue;
      }

      final hMatch = RegExp(r'^(#{1,4})\s+(.+)$').firstMatch(trimmed);
      if (hMatch != null) {
        olCounter = 1;
        blocks.add(
          _RichBlock(
            type: _BlockType.heading,
            level: hMatch.group(1)!.length,
            text: hMatch.group(2)!.trim(),
          ),
        );
        continue;
      }

      if (trimmed.startsWith('> ')) {
        olCounter = 1;
        blocks.add(
          _RichBlock(
            type: _BlockType.quote,
            text: trimmed.substring(2).trim(),
          ),
        );
        continue;
      }

      final ulMatch = RegExp(r'^[-*•]\s+(.+)$').firstMatch(trimmed);
      if (ulMatch != null) {
        olCounter = 1;
        blocks.add(
          _RichBlock(
            type: _BlockType.bullet,
            text: ulMatch.group(1)!.trim(),
          ),
        );
        continue;
      }

      final olMatch = RegExp(r'^(\d+)[.)]\s+(.+)$').firstMatch(trimmed);
      if (olMatch != null) {
        final num = int.tryParse(olMatch.group(1)!) ?? olCounter;
        olCounter = num + 1;
        blocks.add(
          _RichBlock(
            type: _BlockType.ordered,
            level: num,
            text: olMatch.group(2)!.trim(),
          ),
        );
        continue;
      }

      olCounter = 1;
      blocks.add(_RichBlock(type: _BlockType.paragraph, text: trimmed));
    }

    return blocks;
  }

  static String _htmlToRichLines(String html) {
    var s = html;
    // Headings
    for (var lvl = 1; lvl <= 4; lvl++) {
      final hashes = '#' * lvl;
      s = s.replaceAllMapped(
        RegExp('<h$lvl\\b[^>]*>([\\s\\S]*?)</h$lvl>', caseSensitive: false),
        (m) => '\n$hashes ${m.group(1) ?? ''}\n',
      );
    }
    // Blockquotes
    s = s.replaceAllMapped(
      RegExp(r'<blockquote\b[^>]*>([\s\S]*?)</blockquote>', caseSensitive: false),
      (m) => '\n> ${m.group(1) ?? ''}\n',
    );
    // Ordered list items -> 1. ...
    s = s.replaceAllMapped(
      RegExp(r'<ol\b[^>]*>([\s\S]*?)</ol>', caseSensitive: false),
      (m) {
        var idx = 1;
        final inner = (m.group(1) ?? '').replaceAllMapped(
          RegExp(r'<li\b[^>]*>([\s\S]*?)</li>', caseSensitive: false),
          (lm) => '\n${idx++}. ${lm.group(1) ?? ''}\n',
        );
        return '\n$inner\n';
      },
    );
    // Unordered list items -> - ...
    s = s.replaceAllMapped(
      RegExp(r'<li\b[^>]*>([\s\S]*?)</li>', caseSensitive: false),
      (m) => '\n- ${m.group(1) ?? ''}\n',
    );
    // Paragraphs / divs / breaks
    s = s.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'</(p|div|ul|ol|pre)>', caseSensitive: false), '\n');
    s = s.replaceAll(RegExp(r'<(p|div|ul|ol|pre)\b[^>]*>', caseSensitive: false), '');
    // Inline formatting tags -> Markdown markers
    s = s.replaceAllMapped(
      RegExp(r'<(b|strong)\b[^>]*>([\s\S]*?)</\1>', caseSensitive: false),
      (m) => '**${m.group(2) ?? ''}**',
    );
    s = s.replaceAllMapped(
      RegExp(r'<(i|em)\b[^>]*>([\s\S]*?)</\1>', caseSensitive: false),
      (m) => '*${m.group(2) ?? ''}*',
    );
    s = s.replaceAllMapped(
      RegExp(r'<u\b[^>]*>([\s\S]*?)</u>', caseSensitive: false),
      (m) => '__${m.group(1) ?? ''}__',
    );
    s = s.replaceAllMapped(
      RegExp(r'<(s|strike|del)\b[^>]*>([\s\S]*?)</\1>', caseSensitive: false),
      (m) => '~~${m.group(2) ?? ''}~~',
    );
    s = s.replaceAllMapped(
      RegExp(r'<code\b[^>]*>([\s\S]*?)</code>', caseSensitive: false),
      (m) => '`${m.group(1) ?? ''}`',
    );
    s = s.replaceAllMapped(
      RegExp(r'<a\b[^>]*href=["\x27]([^"\x27]+)["\x27][^>]*>([\s\S]*?)</a>', caseSensitive: false),
      (m) => '[${m.group(2) ?? ''}](${m.group(1) ?? ''})',
    );
    // Strip any remaining HTML tags
    s = s.replaceAll(RegExp(r'<[^>]+>'), '');
    return decodeHtmlEntities(s);
  }

  static List<InlineSpan> _buildInlineSpans(
    String text,
    TextStyle base,
    Color linkColor,
    Color codeBg,
  ) {
    final spans = <InlineSpan>[];
    final tokenRegex = RegExp(
      r'(\*\*[^*]+\*\*|__[^_]+__|~~[^~]+~~|\*[^*\n]+\*|`[^`]+`|\[[^\]]+\]\([^)]+\))',
    );

    var cursor = 0;
    for (final match in tokenRegex.allMatches(text)) {
      if (match.start > cursor) {
        spans.add(TextSpan(text: text.substring(cursor, match.start), style: base));
      }
      final tok = match.group(0)!;
      if (tok.startsWith('**') && tok.endsWith('**')) {
        spans.add(
          TextSpan(
            text: tok.substring(2, tok.length - 2),
            style: base.copyWith(fontWeight: FontWeight.w800),
          ),
        );
      } else if (tok.startsWith('__') && tok.endsWith('__')) {
        spans.add(
          TextSpan(
            text: tok.substring(2, tok.length - 2),
            style: base.copyWith(decoration: TextDecoration.underline),
          ),
        );
      } else if (tok.startsWith('~~') && tok.endsWith('~~')) {
        spans.add(
          TextSpan(
            text: tok.substring(2, tok.length - 2),
            style: base.copyWith(decoration: TextDecoration.lineThrough),
          ),
        );
      } else if (tok.startsWith('*') && tok.endsWith('*')) {
        spans.add(
          TextSpan(
            text: tok.substring(1, tok.length - 1),
            style: base.copyWith(fontStyle: FontStyle.italic),
          ),
        );
      } else if (tok.startsWith('`') && tok.endsWith('`')) {
        spans.add(
          TextSpan(
            text: ' ${tok.substring(1, tok.length - 1)} ',
            style: base.copyWith(
              fontFamily: 'monospace',
              backgroundColor: codeBg,
              fontSize: (base.fontSize ?? 13) * 0.92,
            ),
          ),
        );
      } else if (tok.startsWith('[')) {
        final lm = RegExp(r'^\[([^\]]+)\]\(([^)]+)\)$').firstMatch(tok);
        spans.add(
          TextSpan(
            text: lm?.group(1) ?? tok,
            style: base.copyWith(
              color: linkColor,
              decoration: TextDecoration.underline,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
      }
      cursor = match.end;
    }

    if (cursor < text.length) {
      spans.add(TextSpan(text: text.substring(cursor), style: base));
    }
    return spans;
  }

  @override
  Widget build(BuildContext context) {
    final blocks = parseBlocks(content);
    final defaultBase = (baseStyle ??
            TextStyle(
              color: AppColors.text(context),
              fontSize: 13,
              height: 1.45,
            ))
        .copyWith(
      color: baseStyle?.color ?? AppColors.text(context),
    );
    final linkColor = AppColors.isDark(context)
        ? const Color(0xFF38BDF8)
        : const Color(0xFF0284C7);
    final codeBg = AppColors.isDark(context)
        ? Colors.white.withValues(alpha: 0.1)
        : Colors.black.withValues(alpha: 0.07);

    if (blocks.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < blocks.length; i++) ...[
          if (i > 0) const SizedBox(height: 5),
          _buildBlockWidget(blocks[i], defaultBase, linkColor, codeBg),
        ],
      ],
    );
  }

  Widget _buildBlockWidget(
    _RichBlock block,
    TextStyle base,
    Color linkColor,
    Color codeBg,
  ) {
    switch (block.type) {
      case _BlockType.heading:
        final scale = switch (block.level) {
          1 => 1.28,
          2 => 1.16,
          _ => 1.08,
        };
        final hStyle = base.copyWith(
          fontSize: (base.fontSize ?? 13) * scale,
          fontWeight: FontWeight.w900,
        );
        return Text.rich(
          TextSpan(
            children: _buildInlineSpans(block.text, hStyle, linkColor, codeBg),
          ),
        );
      case _BlockType.quote:
        return Container(
          padding: const EdgeInsets.only(left: 10),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: linkColor, width: 3),
            ),
          ),
          child: Text.rich(
            TextSpan(
              children: _buildInlineSpans(
                block.text,
                base.copyWith(fontStyle: FontStyle.italic),
                linkColor,
                codeBg,
              ),
            ),
          ),
        );
      case _BlockType.bullet:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('•  ', style: base.copyWith(fontWeight: FontWeight.w800)),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: _buildInlineSpans(block.text, base, linkColor, codeBg),
                ),
              ),
            ),
          ],
        );
      case _BlockType.ordered:
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${block.level}. ', style: base.copyWith(fontWeight: FontWeight.w800)),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: _buildInlineSpans(block.text, base, linkColor, codeBg),
                ),
              ),
            ),
          ],
        );
      case _BlockType.paragraph:
        return Text.rich(
          TextSpan(
            children: _buildInlineSpans(block.text, base, linkColor, codeBg),
          ),
        );
    }
  }
}

enum _BlockType { paragraph, heading, bullet, ordered, quote }

class _RichBlock {
  final _BlockType type;
  final String text;
  final int level;

  const _RichBlock({
    required this.type,
    required this.text,
    this.level = 1,
  });
}
