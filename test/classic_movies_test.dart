import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:musik_m3u_player/services/classic_movies_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('ClassicMoviesService', () {
    test('curatedCatalog covers every non-Semua category', () {
      for (final cat in ClassicMoviesService.categories) {
        if (cat == 'Semua') continue;
        final items = ClassicMoviesService.filterCurated(category: cat);
        expect(
          items,
          isNotEmpty,
          reason: 'Expected curated movies in category "$cat"',
        );
      }
    });

    test('filterCurated filters by category and search query', () {
      final horror = ClassicMoviesService.filterCurated(
        category: 'Horor & Thriller',
        query: 'zombie',
      );
      expect(horror.length, 1);
      expect(horror.first.identifier, 'night_of_the_living_dead');

      final empty = ClassicMoviesService.filterCurated(
        category: 'Komedi Klasik',
        query: 'Nosferatu',
      );
      expect(empty, isEmpty);
    });

    test('pickBestMp4File prefers h.264/MPEG4 mp4 over small/other files', () {
      final picked = ClassicMoviesService.pickBestMp4File([
        {'name': 'movie.ogv', 'format': 'Ogg Video', 'size': '100000'},
        {'name': 'movie_512kb.mp4', 'format': '512Kb MPEG4', 'size': '50000'},
        {'name': 'movie_hd.mp4', 'format': 'h.264', 'size': '250000000'},
      ]);
      expect(picked, 'movie_hd.mp4');
    });

    test('resolveStreamUrl parses Archive.org metadata and encodes URL',
        () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/metadata/sample_classic_1950');
        return http.Response(
          jsonEncode({
            'files': [
              {
                'name': 'Sample Classic (1950).mp4',
                'format': 'MPEG4',
                'size': '12000000',
              },
            ],
          }),
          200,
        );
      });

      final url = await ClassicMoviesService.resolveStreamUrl(
        'sample_classic_1950',
        client: client,
      );
      expect(
        url,
        'https://archive.org/download/sample_classic_1950/Sample%20Classic%20(1950).mp4',
      );
    });

    test('searchArchiveMovies parses Archive.org search response cleanly',
        () async {
      final client = MockClient((req) async {
        expect(req.url.path, '/advancedsearch.php');
        return http.Response(
          jsonEncode({
            'response': {
              'docs': [
                {
                  'identifier': 'charade_test',
                  'title': 'Charade',
                  'year': '1963',
                  'description': '<p>Classic mystery.</p>',
                  'runtime': '1:53:00',
                },
              ],
            },
          }),
          200,
        );
      });

      final res = await ClassicMoviesService.searchArchiveMovies(
        'Charade',
        category: 'Drama & Noir',
        client: client,
      );
      expect(res.length, 1);
      expect(res.first.identifier, 'charade_test');
      expect(res.first.description, 'Classic mystery.');
      expect(res.first.category, 'Drama & Noir');
    });

    test('home card slot preference defaults and persists swaps', () async {
      SharedPreferences.setMockInitialValues({});
      expect(
        await ClassicMoviesService.getHomeCardSlot(),
        ClassicMoviesService.slotReplacePlaylistTv,
      );

      await ClassicMoviesService.setHomeCardSlot(
        ClassicMoviesService.slotReplaceNewTube,
      );
      expect(
        await ClassicMoviesService.getHomeCardSlot(),
        ClassicMoviesService.slotReplaceNewTube,
      );
    });
  });
}
