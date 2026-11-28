import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musik_m3u_player/widgets/rich_content_view.dart';

void main() {
  group('RichContentView', () {
    test('toPlainSummary strips HTML, Markdown, and script tags cleanly', () {
      const html =
          '<p><b>Rilis v2.0</b>: Fitur baru!</p><ul><li>Mode Gelap</li><li>Chat Pembeli</li></ul><script>alert(1)</script>';
      final plain = RichContentView.toPlainSummary(html);
      expect(plain, contains('Rilis v2.0: Fitur baru!'));
      expect(plain, contains('• Mode Gelap'));
      expect(plain, contains('• Chat Pembeli'));
      expect(plain, isNot(contains('<p>')));
      expect(plain, isNot(contains('alert(1)')));

      const md = '# Judul Update\n**Tebal** dan [Link](https://example.com)';
      final plainMd = RichContentView.toPlainSummary(md);
      expect(plainMd, contains('Judul Update'));
      expect(plainMd, contains('Tebal dan Link'));
      expect(plainMd, isNot(contains('https://example.com')));
    });

    test('parseBlocks converts HTML and Markdown into structured blocks', () {
      const html =
          '<h2>Pembaruan</h2><p>Halo <strong>User</strong>!</p><ol><li>Satu</li><li>Dua</li></ol>';
      final blocks = RichContentView.parseBlocks(html);
      expect(blocks.length, 4);

      const md = '# Header\n> Catatan penting\n- Item A\n1. Langkah 1';
      final mdBlocks = RichContentView.parseBlocks(md);
      expect(mdBlocks.length, 4);
    });

    testWidgets('renders formatted Markdown and HTML without throwing',
        (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: RichContentView(
              content:
                  '<h2>Info Penting</h2><p>Gunakan <b>fitur baru</b> &amp; cek <i>catatan</i>:</p><ul><li>Item 1</li></ul><p>Atau **Markdown** `kode` [tautan](https://example.com)</p>',
            ),
          ),
        ),
      );
      expect(find.textContaining('Info Penting'), findsOneWidget);
      expect(find.textContaining('Item 1'), findsOneWidget);
    });
  });
}
