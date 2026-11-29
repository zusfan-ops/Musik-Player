import 'package:flutter/material.dart';

import '../models/music_models.dart';
import '../services/classic_movies_service.dart';
import '../theme/app_theme.dart';
import '../widgets/store_management_sheets.dart';
import 'm3u_video_player_screen.dart';

class ClassicMoviesScreen extends StatefulWidget {
  final VoidCallback? onHomeCardSlotChanged;

  const ClassicMoviesScreen({
    super.key,
    this.onHomeCardSlotChanged,
  });

  static Future<void> show(
    BuildContext context, {
    VoidCallback? onHomeCardSlotChanged,
  }) async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => ClassicMoviesScreen(
          onHomeCardSlotChanged: onHomeCardSlotChanged,
        ),
      ),
    );
  }

  @override
  State<ClassicMoviesScreen> createState() => _ClassicMoviesScreenState();
}

class _ClassicMoviesScreenState extends State<ClassicMoviesScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedCategory = 'Semua';
  bool _searchingArchive = false;
  bool _showingArchiveResults = false;
  List<ClassicMovie> _archiveResults = const [];
  String _cardSlot = ClassicMoviesService.slotReplacePlaylistTv;

  @override
  void initState() {
    super.initState();
    _loadSlot();
  }

  Future<void> _loadSlot() async {
    final slot = await ClassicMoviesService.getHomeCardSlot();
    if (!mounted) return;
    setState(() => _cardSlot = slot);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  List<ClassicMovie> get _displayedMovies {
    if (_showingArchiveResults) {
      return _archiveResults;
    }
    return ClassicMoviesService.filterCurated(
      category: _selectedCategory,
      query: _searchCtrl.text,
    );
  }

  Future<void> _runArchiveSearch() async {
    final q = _searchCtrl.text.trim();
    if (q.isEmpty) {
      setState(() {
        _showingArchiveResults = false;
        _archiveResults = const [];
      });
      return;
    }
    setState(() => _searchingArchive = true);
    final res = await ClassicMoviesService.searchArchiveMovies(
      q,
      category: _selectedCategory,
    );
    if (!mounted) return;
    setState(() {
      _searchingArchive = false;
      _showingArchiveResults = true;
      _archiveResults = res;
    });
  }

  Future<void> _playMovie(ClassicMovie movie) async {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => const Center(
        child: Card(
          child: Padding(
            padding: EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 12),
                Text('Menyiapkan stream film klasik...'),
              ],
            ),
          ),
        ),
      ),
    );

    final streamUrl =
        await ClassicMoviesService.resolveStreamUrl(movie.identifier);
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).pop();

    if (streamUrl == null || streamUrl.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Stream MP4 tidak tersedia untuk film ini. Coba judul lain.',
          ),
        ),
      );
      return;
    }

    final track = TrackItem(
      id: 'classic:${movie.identifier}',
      title: movie.year.isNotEmpty
          ? '${movie.title} (${movie.year})'
          : movie.title,
      artist: 'Film Klasik • ${movie.category}',
      album: 'Public Domain Cinema',
      groupTitle: movie.category,
      sourceType: TrackSourceType.remoteStream,
      pathOrUrl: streamUrl,
      directoryPath: 'classic_movies',
      directoryName: 'Film Klasik',
      isVideo: true,
      artworkUrl: movie.posterUrl,
    );

    await M3uPlaybackLauncher.playItemList(
      context,
      [track],
      forceVideoPlayer: true,
    );
  }

  Future<void> _showMovieDetail(ClassicMovie movie) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.network(
                        movie.posterUrl,
                        width: 90,
                        height: 128,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => Container(
                          width: 90,
                          height: 128,
                          color: AppColors.elevated(ctx),
                          child: const Icon(Icons.movie_rounded, size: 36),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.netflixRed.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              movie.category,
                              style: const TextStyle(
                                color: AppColors.netflixRed,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            movie.title,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w900,
                              color: AppColors.text(ctx),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            [
                              if (movie.year.isNotEmpty) movie.year,
                              if (movie.runtime.isNotEmpty) movie.runtime,
                              'Public Domain',
                            ].join(' • '),
                            style: TextStyle(
                              fontSize: 12.5,
                              color: AppColors.subtext(ctx),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  movie.description.isNotEmpty
                      ? movie.description
                      : 'Film klasik public domain dari arsip Internet Archive.',
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13.5,
                    height: 1.4,
                    color: AppColors.text(ctx),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.netflixRed,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () {
                      Navigator.pop(ctx);
                      _playMovie(movie);
                    },
                    icon: const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      'Putar Film Sekarang',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _updateCardSlot(String slot) async {
    await ClassicMoviesService.setHomeCardSlot(slot);
    if (!mounted) return;
    setState(() => _cardSlot = slot);
    widget.onHomeCardSlotChanged?.call();
    final label = switch (slot) {
      ClassicMoviesService.slotReplaceNewTube =>
        'Card Home: Film Klasik menggantikan NewTube',
      ClassicMoviesService.slotHide =>
        'Card Home: dikembalikan ke NewTube & Playlist TV',
      _ => 'Card Home: Film Klasik menggantikan Playlist TV',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final movies = _displayedMovies;
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.bg(context),
        foregroundColor: textColor,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Film Klasik',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            Text(
              'Public Domain Cinema • Legal & Gratis',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Atur Card di Beranda',
            icon: const Icon(Icons.dashboard_customize_rounded),
            onSelected: _updateCardSlot,
            itemBuilder: (_) => [
              CheckedPopupMenuItem(
                value: ClassicMoviesService.slotReplacePlaylistTv,
                checked:
                    _cardSlot == ClassicMoviesService.slotReplacePlaylistTv,
                child: const Text('Card Beranda: Gantikan Playlist TV'),
              ),
              CheckedPopupMenuItem(
                value: ClassicMoviesService.slotReplaceNewTube,
                checked: _cardSlot == ClassicMoviesService.slotReplaceNewTube,
                child: const Text('Card Beranda: Gantikan NewTube'),
              ),
              CheckedPopupMenuItem(
                value: ClassicMoviesService.slotHide,
                checked: _cardSlot == ClassicMoviesService.slotHide,
                child: const Text('Card Beranda: Hanya di Sidebar/Menu'),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchCtrl,
                    style: TextStyle(color: textColor),
                    onChanged: (_) {
                      if (_showingArchiveResults &&
                          _searchCtrl.text.trim().isEmpty) {
                        setState(() {
                          _showingArchiveResults = false;
                          _archiveResults = const [];
                        });
                      } else {
                        setState(() {});
                      }
                    },
                    onSubmitted: (_) => _runArchiveSearch(),
                    decoration: InputDecoration(
                      hintText: 'Cari film klasik atau arsip public domain...',
                      hintStyle: TextStyle(color: subtextColor, fontSize: 13.5),
                      prefixIcon: Icon(Icons.search_rounded, color: subtextColor),
                      suffixIcon: _searchCtrl.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchCtrl.clear();
                                setState(() {
                                  _showingArchiveResults = false;
                                  _archiveResults = const [];
                                });
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: AppColors.elevated(context),
                      isDense: true,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: _searchingArchive ? null : _runArchiveSearch,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.netflixRed,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                  ),
                  icon: _searchingArchive
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.travel_explore_rounded, size: 18),
                  label: const Text('Arsip'),
                ),
              ],
            ),
          ),

          // Dedicated Category Chips (Kategori Tersendiri)
          SizedBox(
            height: 44,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              itemCount: ClassicMoviesService.categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (_, idx) {
                final cat = ClassicMoviesService.categories[idx];
                final selected = _selectedCategory == cat;
                return ChoiceChip(
                  label: Text(cat),
                  selected: selected,
                  selectedColor: AppColors.netflixRed,
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : textColor,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  onSelected: (_) {
                    setState(() {
                      _selectedCategory = cat;
                      _showingArchiveResults = false;
                    });
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 6),
          const PlacementAdBanner(
            placement: 'classic_movies',
            padding: EdgeInsets.fromLTRB(16, 2, 16, 8),
          ),

          // Movie Grid
          Expanded(
            child: movies.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.movie_creation_outlined,
                            size: 46,
                            color: subtextColor,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Film tidak ditemukan di kategori ini.',
                            style: TextStyle(
                              color: textColor,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            'Tekan tombol "Arsip" untuk mencari langsung di koleksi Public Domain Internet Archive.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: subtextColor, fontSize: 12.5),
                          ),
                        ],
                      ),
                    ),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final w = constraints.maxWidth;
                      final cols = w >= 1100
                          ? 6
                          : w >= 800
                              ? 4
                              : w >= 540
                                  ? 3
                                  : 2;
                      return GridView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                        itemCount: movies.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: cols,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.62,
                        ),
                        itemBuilder: (_, idx) {
                          final movie = movies[idx];
                          return InkWell(
                            onTap: () => _showMovieDetail(movie),
                            borderRadius: BorderRadius.circular(14),
                            child: Container(
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppColors.isDark(context)
                                      ? Colors.white.withValues(alpha: 0.08)
                                      : Colors.black.withValues(alpha: 0.07),
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(
                                    child: Stack(
                                      fit: StackFit.expand,
                                      children: [
                                        Image.network(
                                          movie.posterUrl,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => Container(
                                            color: AppColors.elevated(context),
                                            child: Icon(
                                              Icons.movie_filter_rounded,
                                              size: 36,
                                              color: subtextColor,
                                            ),
                                          ),
                                        ),
                                        if (movie.year.isNotEmpty)
                                          Positioned(
                                            top: 8,
                                            left: 8,
                                            child: Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                horizontal: 7,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: Colors.black
                                                    .withValues(alpha: 0.72),
                                                borderRadius:
                                                    BorderRadius.circular(6),
                                              ),
                                              child: Text(
                                                movie.year,
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 10.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                          ),
                                        Positioned(
                                          right: 8,
                                          bottom: 8,
                                          child: CircleAvatar(
                                            radius: 16,
                                            backgroundColor:
                                                AppColors.netflixRed,
                                            child: const Icon(
                                              Icons.play_arrow_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.all(10),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          movie.title,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: textColor,
                                            fontWeight: FontWeight.w800,
                                            fontSize: 12.5,
                                            height: 1.2,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          [
                                            movie.category,
                                            if (movie.runtime.isNotEmpty)
                                              movie.runtime,
                                          ].join(' • '),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: subtextColor,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
