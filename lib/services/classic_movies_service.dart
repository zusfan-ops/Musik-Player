import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ClassicMovie {
  final String identifier;
  final String title;
  final String year;
  final String category;
  final String description;
  final String runtime;
  final String posterUrl;

  const ClassicMovie({
    required this.identifier,
    required this.title,
    required this.year,
    required this.category,
    required this.description,
    this.runtime = '',
    String? posterUrl,
  }) : posterUrl = posterUrl ?? 'https://archive.org/services/img/$identifier';

  String get archivePageUrl => 'https://archive.org/details/$identifier';
}

class ClassicMoviesService {
  static const String _cardSlotPrefKey = 'home_classic_movies_card_slot';

  /// Valid values:
  /// - `replace_playlist_tv` (default): replaces Playlist TV shortcut card on Home
  /// - `replace_newtube`: replaces NewTube shortcut card on Home
  /// - `hide`: keeps original Home cards (Film Klasik still accessible from Sidebar / Menu Lainnya)
  static const String slotReplacePlaylistTv = 'replace_playlist_tv';
  static const String slotReplaceNewTube = 'replace_newtube';
  static const String slotHide = 'hide';

  static const List<String> categories = [
    'Semua',
    'Horor & Thriller',
    'Sci-Fi & Fantasi',
    'Komedi Klasik',
    'Drama & Noir',
    'Animasi & Kartun',
    'Dokumenter & Arsip',
  ];

  static const List<ClassicMovie> curatedCatalog = [
    // Horor & Thriller
    ClassicMovie(
      identifier: 'night_of_the_living_dead',
      title: 'Night of the Living Dead',
      year: '1968',
      category: 'Horor & Thriller',
      runtime: '1j 36m',
      description:
          'Film zombie klasik karya George A. Romero tentang sekelompok orang yang bertahan di sebuah rumah pedesaan.',
    ),
    ClassicMovie(
      identifier: 'Nosferatu_1922',
      title: 'Nosferatu',
      year: '1922',
      category: 'Horor & Thriller',
      runtime: '1j 34m',
      description:
          'Film vampir bisu ekspresionis Jerman yang menjadi ikon horor klasik dunia.',
    ),
    ClassicMovie(
      identifier: 'house_on_haunted_hill_1959',
      title: 'House on Haunted Hill',
      year: '1959',
      category: 'Horor & Thriller',
      runtime: '1j 15m',
      description:
          'Miliarder eksentrik mengundang lima orang menginap semalam di rumah berhantu dengan imbalan hadiah besar.',
    ),
    ClassicMovie(
      identifier: 'CarnivalofSouls',
      title: 'Carnival of Souls',
      year: '1962',
      category: 'Horor & Thriller',
      runtime: '1j 18m',
      description:
          'Seorang wanita yang selamat dari kecelakaan mobil mulai dihantui sosok misterius dan paviliun karnaval terbengkalai.',
    ),

    // Sci-Fi & Fantasi
    ClassicMovie(
      identifier: 'LeVoyageDansLaLune1902',
      title: 'A Trip to the Moon',
      year: '1902',
      category: 'Sci-Fi & Fantasi',
      runtime: '14m',
      description:
          'Karya legendaris Georges Melies dan film fiksi ilmiah pertama dalam sejarah sinema.',
    ),
    ClassicMovie(
      identifier: 'Plan_9_from_Outer_Space_1959',
      title: 'Plan 9 from Outer Space',
      year: '1959',
      category: 'Sci-Fi & Fantasi',
      runtime: '1j 19m',
      description:
          'Klasik kultus fiksi ilmiah tentang invasi alien yang membangkitkan kembali orang mati di Bumi.',
    ),
    ClassicMovie(
      identifier: 'TheLittleShopOfHorrors',
      title: 'The Little Shop of Horrors',
      year: '1960',
      category: 'Sci-Fi & Fantasi',
      runtime: '1j 12m',
      description:
          'Komedi horor-fantasi tentang pegawai toko bunga yang merawat tanaman pemakan daging.',
    ),
    ClassicMovie(
      identifier: 'ThingsToCome1936',
      title: 'Things to Come',
      year: '1936',
      category: 'Sci-Fi & Fantasi',
      runtime: '1j 37m',
      description:
          'Epik fiksi ilmiah adaptasi novel H.G. Wells tentang masa depan peradaban manusia.',
    ),

    // Komedi Klasik
    ClassicMovie(
      identifier: 'TheKid1921',
      title: 'The Kid',
      year: '1921',
      category: 'Komedi Klasik',
      runtime: '53m',
      description:
          'Mahakarya komedi-drama Charlie Chaplin tentang pengembara baik hati yang merawat anak yatim.',
    ),
    ClassicMovie(
      identifier: 'the_gold_rush_1925',
      title: 'The Gold Rush',
      year: '1925',
      category: 'Komedi Klasik',
      runtime: '1j 35m',
      description:
          'Petualangan klasik Charlie Chaplin mencari emas di tengah badai salju Klondike.',
    ),
    ClassicMovie(
      identifier: 'TheGeneral1926',
      title: 'The General',
      year: '1926',
      category: 'Komedi Klasik',
      runtime: '1j 18m',
      description:
          'Komedi aksi bisu terbaik Buster Keaton tentang pengejaran lokomotif kereta api.',
    ),
    ClassicMovie(
      identifier: 'HisGirlFriday1940',
      title: 'His Girl Friday',
      year: '1940',
      category: 'Komedi Klasik',
      runtime: '1j 32m',
      description:
          'Komedi cepat penuh dialog cerdas dibintangi Cary Grant dan Rosalind Russell.',
    ),

    // Drama & Noir
    ClassicMovie(
      identifier: 'Charade1963',
      title: 'Charade',
      year: '1963',
      category: 'Drama & Noir',
      runtime: '1j 53m',
      description:
          'Misteri romantis klasik di Paris dibintangi Audrey Hepburn dan Cary Grant.',
    ),
    ClassicMovie(
      identifier: 'DOA_1949',
      title: 'D.O.A.',
      year: '1949',
      category: 'Drama & Noir',
      runtime: '1j 23m',
      description:
          'Film noir ikonik tentang seorang pria yang berusaha mengungkap pembunuhnya sendiri sebelum racun bekerja.',
    ),
    ClassicMovie(
      identifier: 'Detour1945',
      title: 'Detour',
      year: '1945',
      category: 'Drama & Noir',
      runtime: '1j 07m',
      description:
          'Noir klasik tentang musisi yang terjebak serangkaian nasib buruk dalam perjalanan ke California.',
    ),
    ClassicMovie(
      identifier: 'TheStranger1946',
      title: 'The Stranger',
      year: '1946',
      category: 'Drama & Noir',
      runtime: '1j 35m',
      description:
          'Thriller klasik garapan Orson Welles tentang perburuan buronan perang di kota kecil.',
    ),

    // Animasi & Kartun
    ClassicMovie(
      identifier: 'superman_the_mad_scientist_1941',
      title: 'Superman: The Mad Scientist',
      year: '1941',
      category: 'Animasi & Kartun',
      runtime: '10m',
      description:
          'Episode perdana animasi klasik Superman produksi Fleischer Studios tahun 1941.',
    ),
    ClassicMovie(
      identifier: 'popeye_sindbad',
      title: 'Popeye Meets Sindbad the Sailor',
      year: '1936',
      category: 'Animasi & Kartun',
      runtime: '16m',
      description:
          'Kartun klasik berwarna Popeye berhadapan dengan bajak laut raksasa Sindbad.',
    ),
    ClassicMovie(
      identifier: 'GulliversTravels1939',
      title: "Gulliver's Travels",
      year: '1939',
      category: 'Animasi & Kartun',
      runtime: '1j 16m',
      description:
          'Film animasi panjang klasik tentang pelaut yang terdampar di negeri kurcaci Lilliput.',
    ),

    // Dokumenter & Arsip
    ClassicMovie(
      identifier: 'Apollo11_1969_NASA',
      title: 'Apollo 11: Mission Highlights',
      year: '1969',
      category: 'Dokumenter & Arsip',
      runtime: '28m',
      description:
          'Arsip dokumenter resmi NASA mengenai misi pendaratan manusia pertama di Bulan.',
    ),
    ClassicMovie(
      identifier: 'NanookOfTheNorth1922',
      title: 'Nanook of the North',
      year: '1922',
      category: 'Dokumenter & Arsip',
      runtime: '1j 18m',
      description:
          'Film dokumenter panjang pertama di dunia tentang kehidupan suku Inuit di Kutub Utara.',
    ),
  ];

  static final Map<String, String> _resolvedUrlCache = {};

  static Future<String> getHomeCardSlot() async {
    final prefs = await SharedPreferences.getInstance();
    final val = prefs.getString(_cardSlotPrefKey);
    if (val == slotReplacePlaylistTv ||
        val == slotReplaceNewTube ||
        val == slotHide) {
      return val!;
    }
    return slotReplacePlaylistTv;
  }

  static Future<void> setHomeCardSlot(String slot) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_cardSlotPrefKey, slot);
  }

  static List<ClassicMovie> filterCurated({
    required String category,
    String query = '',
  }) {
    final q = query.trim().toLowerCase();
    return curatedCatalog.where((m) {
      final catOk = category == 'Semua' || m.category == category;
      if (!catOk) return false;
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) ||
          m.year.toLowerCase().contains(q) ||
          m.description.toLowerCase().contains(q) ||
          m.category.toLowerCase().contains(q);
    }).toList();
  }

  /// Searches Internet Archive public domain movie collections safely.
  static Future<List<ClassicMovie>> searchArchiveMovies(
    String query, {
    String category = 'Semua',
    http.Client? client,
  }) async {
    final cleanQ = query.trim().replaceAll(RegExp(r'["\(\):]'), ' ');
    if (cleanQ.isEmpty) {
      return filterCurated(category: category);
    }

    final collection = switch (category) {
      'Animasi & Kartun' => 'animationandcartoons',
      'Dokumenter & Arsip' => 'nasa OR prelinger OR feature_films',
      _ => 'feature_films',
    };

    final rawQuery =
        '($cleanQ) AND collection:($collection) AND mediatype:(movies) NOT subject:(adult OR exploitation OR erotica)';

    final uri = Uri.https('archive.org', '/advancedsearch.php', {
      'q': rawQuery,
      'fl[]': 'identifier,title,year,description,runtime',
      'sort[]': 'downloads desc',
      'rows': '24',
      'page': '1',
      'output': 'json',
    });

    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final res = await httpClient
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return [];
      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return [];
      final docs = (decoded['response'] as Map?)?['docs'];
      if (docs is! List) return [];

      final results = <ClassicMovie>[];
      for (final d in docs) {
        if (d is! Map) continue;
        final id = (d['identifier'] ?? '').toString().trim();
        final title = (d['title'] ?? '').toString().trim();
        if (id.isEmpty || title.isEmpty) continue;
        final descRaw = d['description'];
        final desc = descRaw is List
            ? descRaw.join(' ')
            : (descRaw ?? 'Film arsip public domain Internet Archive.').toString();
        results.add(
          ClassicMovie(
            identifier: id,
            title: title,
            year: (d['year'] ?? '').toString().trim(),
            category: category == 'Semua' ? 'Arsip Publik' : category,
            description: desc.replaceAll(RegExp(r'<[^>]*>'), '').trim(),
            runtime: (d['runtime'] ?? '').toString().trim(),
          ),
        );
      }
      return results;
    } catch (_) {
      return [];
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Resolves a playable `.mp4` stream URL from Internet Archive metadata API.
  static Future<String?> resolveStreamUrl(
    String identifier, {
    http.Client? client,
  }) async {
    final cached = _resolvedUrlCache[identifier];
    if (cached != null) return cached;

    final uri = Uri.https('archive.org', '/metadata/$identifier');
    final httpClient = client ?? http.Client();
    final shouldClose = client == null;
    try {
      final res = await httpClient
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 12));
      if (res.statusCode != 200) return null;

      final decoded = jsonDecode(res.body);
      if (decoded is! Map) return null;
      final files = decoded['files'];
      if (files is! List) return null;

      String? bestName = pickBestMp4File(files);
      if (bestName == null || bestName.isEmpty) return null;

      final encodedName = bestName
          .split('/')
          .map(Uri.encodeComponent)
          .join('/');
      final url = 'https://archive.org/download/$identifier/$encodedName';
      _resolvedUrlCache[identifier] = url;
      return url;
    } catch (_) {
      return null;
    } finally {
      if (shouldClose) httpClient.close();
    }
  }

  /// Picks the best `.mp4` entry from an Internet Archive `files` array.
  static String? pickBestMp4File(List<dynamic> files) {
    final mp4s = <Map<String, dynamic>>[];
    for (final f in files) {
      if (f is! Map) continue;
      final name = (f['name'] ?? '').toString();
      if (!name.toLowerCase().endsWith('.mp4')) continue;
      mp4s.add(Map<String, dynamic>.from(f));
    }
    if (mp4s.isEmpty) return null;

    // Prefer h.264 / MPEG4 standard derivative, avoiding huge >1.5GB raw files if smaller exists
    mp4s.sort((a, b) {
      int score(Map<String, dynamic> f) {
        final format = (f['format'] ?? '').toString().toLowerCase();
        final name = (f['name'] ?? '').toString().toLowerCase();
        final size = int.tryParse((f['size'] ?? '0').toString()) ?? 0;
        var s = 0;
        if (format.contains('h.264') || format.contains('mpeg4')) s += 20;
        if (!name.contains('_512kb')) s += 5;
        if (size > 0 && size < 900 * 1024 * 1024) s += 10;
        return s;
      }

      return score(b).compareTo(score(a));
    });

    return mp4s.first['name']?.toString();
  }
}
