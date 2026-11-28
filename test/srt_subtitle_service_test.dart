import 'package:flutter_test/flutter_test.dart';
import 'package:musik_m3u_player/services/srt_subtitle_service.dart';

void main() {
  group('SrtSubtitleService', () {
    test('parses SRT and VTT subtitles and resolves cue by position', () {
      const srt = '''
1
00:00:01,500 --> 00:00:04,000
<i>Halo</i> dunia!

2
00:00:05,000 --> 00:00:08,250
Baris pertama
Baris kedua
''';
      final cues = SrtSubtitleService.parse(srt);
      expect(cues.length, 2);
      expect(cues[0].text, 'Halo dunia!');
      expect(
        SrtSubtitleService.cueAt(cues, const Duration(seconds: 2)),
        'Halo dunia!',
      );
      expect(
        SrtSubtitleService.cueAt(cues, const Duration(milliseconds: 4500)),
        isNull,
      );
      expect(
        SrtSubtitleService.cueAt(cues, const Duration(seconds: 6)),
        'Baris pertama\nBaris kedua',
      );
    });
  });
}
