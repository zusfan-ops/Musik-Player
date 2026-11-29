import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/music_models.dart';
import '../providers/music_provider.dart';
import '../services/newtube_service.dart';
import '../theme/app_theme.dart';
import '../widgets/store_management_sheets.dart';
import 'm3u_video_player_screen.dart';

class NewTubeScreen extends StatefulWidget {
  const NewTubeScreen({super.key});

  @override
  State<NewTubeScreen> createState() => _NewTubeScreenState();
}

class _NewTubeScreenState extends State<NewTubeScreen>
    with AutomaticKeepAliveClientMixin {
  final TextEditingController _searchCtrl = TextEditingController();
  List<NewTubeItem> _results = const [];
  List<NewTubeItem> _similarVideos = const [];
  List<NewTubeItem> _shorts = const [];
  List<NewTubePlaylistItem> _playlists = const [];
  bool _isSearching = false;
  bool _defaultVideoMode = false;
  bool _controlsExpanded = true;
  String _activeTab = 'Semua'; // Semua | Video | Shorts | Playlist
  String? _loadingItemId;
  String? _error;

  List<String> _quickQueries = List<String>.from(
    YouTubeRecommendationPrefs.defaultQuickQueries,
  );

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    unawaited(_initPersonalizedFeed());
  }

  Future<void> _initPersonalizedFeed() async {
    final queries = await YouTubeRecommendationPrefs.getQuickQueries();
    final initial = await YouTubeRecommendationPrefs.getInitialQuery();
    if (!mounted) return;
    setState(() => _quickQueries = queries);
    await _runSearch(initial, recordHistory: false);
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _runSearch(
    String query, {
    bool recordHistory = true,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return;

    if (recordHistory) {
      unawaited(
        YouTubeRecommendationPrefs.recordSearch(q).then((_) async {
          final updated = await YouTubeRecommendationPrefs.getQuickQueries();
          if (mounted) setState(() => _quickQueries = updated);
        }),
      );
    }

    // Direct YouTube Playlist URL import
    final directPlaylistId = NewTubeService.extractPlaylistId(q);
    if (directPlaylistId != null) {
      setState(() {
        _isSearching = true;
        _error = null;
      });
      try {
        final summary =
            await NewTubeService.fetchPlaylistSummary(directPlaylistId);
        if (!mounted) return;
        setState(() => _isSearching = false);
        await _openPlaylist(summary);
        return;
      } catch (e) {
        if (!mounted) return;
        setState(() {
          _error = 'Gagal membuka link playlist: $e';
          _isSearching = false;
        });
        return;
      }
    }

    setState(() {
      _isSearching = true;
      _error = null;
    });

    try {
      final results = await Future.wait([
        NewTubeService.searchVideos(q),
        NewTubeService.searchPlaylists(q),
        NewTubeService.searchShorts(q).catchError((_) => const <NewTubeItem>[]),
      ]);
      if (!mounted) return;
      setState(() {
        _results = results[0] as List<NewTubeItem>;
        _playlists = results[1] as List<NewTubePlaylistItem>;
        _shorts = results[2] as List<NewTubeItem>;
        _similarVideos = const [];
        _isSearching = false;
      });
      unawaited(
        NewTubeService.fetchRelatedOrSimilar(q, _results).then((sim) {
          if (mounted && sim.isNotEmpty) {
            setState(() => _similarVideos = sim);
          }
        }),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat pencarian YouTube: $e';
        _isSearching = false;
      });
    }
  }

  Future<void> _openPlaylist(NewTubePlaylistItem pl) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _YouTubePlaylistSheet(
        playlist: pl,
        defaultVideoMode: _defaultVideoMode,
      ),
    );
  }

  Future<void> _playItem(
    NewTubeItem item, {
    required bool asVideo,
    bool queueOnly = false,
    int? itemIndex,
    List<NewTubeItem>? overrideSourceList,
  }) async {
    if (_loadingItemId != null) return;
    setState(() => _loadingItemId = item.videoId);
    unawaited(YouTubeRecommendationPrefs.recordPlay(item));
    unawaited(
      NewTubeService.fetchRelatedOrSimilar(
        item.author.isNotEmpty ? item.author : item.title,
        [item, ..._results],
      ).then((sim) {
        if (mounted && sim.isNotEmpty) {
          setState(() => _similarVideos = sim);
        }
      }),
    );

    try {
      if (!asVideo && !queueOnly) {
        final music = context.read<MusicProvider>();
        final sourceList = overrideSourceList ?? _results;
        final foundIdx = sourceList.indexWhere((r) => r.videoId == item.videoId);
        final effectiveList = foundIdx >= 0 ? sourceList : <NewTubeItem>[item];
        final effectiveIdx = foundIdx >= 0 ? foundIdx : 0;
        final ok = await music.playNewTubePlaylist(
          effectiveList,
          initialIndex: effectiveIdx,
        );
        if (!mounted) return;
        if (!ok) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Stream audio video ini tidak dapat diakses saat ini. Coba video lain.',
              ),
            ),
          );
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Memutar audio background + antrean: ${item.title}'),
            duration: const Duration(seconds: 2),
          ),
        );
        return;
      }

      if (!asVideo && queueOnly) {
        final music = context.read<MusicProvider>();
        final track = await music.resolveNewTubeAudioTrack(item);
        if (!mounted) return;
        if (track == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'Stream audio video ini tidak dapat diakses saat ini. Coba video lain.',
              ),
            ),
          );
          return;
        }
        await music.addToQueue(track);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ditambahkan ke antrean: ${item.title}')),
          );
        }
        return;
      }

      final resolved = asVideo
          ? await NewTubeService.resolveVideoStream(item.videoId)
          : await NewTubeService.resolveAudioStream(item.videoId);
      if (!mounted) return;
      if (resolved == null || resolved.url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Stream video ini tidak dapat diakses saat ini. Coba video lain.',
            ),
          ),
        );
        return;
      }

      final track = item.toTrackItem(
        streamUrl: resolved.url,
        httpHeaders: resolved.headers,
        asVideo: asVideo,
      );
      if (queueOnly) {
        await context.read<MusicProvider>().addToQueue(track);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Ditambahkan ke antrean: ${item.title}')),
          );
        }
        return;
      }

      final sourceList = overrideSourceList ?? _results;
      final foundIdx = sourceList.indexWhere((r) => r.videoId == item.videoId);
      final videoTracks = foundIdx < 0
          ? <TrackItem>[track]
          : sourceList
              .map(
                (r) => r.videoId == item.videoId
                    ? track
                    : r.toTrackItem(
                        streamUrl:
                            'https://www.youtube.com/watch?v=${r.videoId}',
                        asVideo: true,
                      ),
              )
              .toList();
      final targetIdx = foundIdx < 0 ? 0 : foundIdx;

      await M3uPlaybackLauncher.playItemList(
        context,
        videoTracks,
        initialIndex: targetIdx,
        forceVideoPlayer: true,
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memutar: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _loadingItemId = null);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final showPlaylists = _activeTab == 'Semua' || _activeTab == 'Playlist';
    final showShorts = _activeTab == 'Semua' || _activeTab == 'Shorts';
    final showVideos = _activeTab == 'Semua' || _activeTab == 'Video';

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.smart_display_rounded,
              color: AppColors.netflixRed,
              size: 24,
            ),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'NewTube',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w900),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: _controlsExpanded
                ? 'Sembunyikan Pencarian & Filter'
                : 'Tampilkan Pencarian & Filter',
            icon: Icon(
              _controlsExpanded
                  ? Icons.keyboard_arrow_up_rounded
                  : Icons.search_rounded,
            ),
            onPressed: () =>
                setState(() => _controlsExpanded = !_controlsExpanded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: AppColors.highlight(context),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.isDark(context)
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.08),
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _ModeTogglePill(
                    icon: Icons.headphones_rounded,
                    label: 'Audio',
                    selected: !_defaultVideoMode,
                    onTap: () => setState(() => _defaultVideoMode = false),
                  ),
                  const SizedBox(width: 2),
                  _ModeTogglePill(
                    icon: Icons.ondemand_video_rounded,
                    label: 'Video',
                    selected: _defaultVideoMode,
                    onTap: () => setState(() => _defaultVideoMode = true),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          AnimatedCrossFade(
            duration: const Duration(milliseconds: 220),
            crossFadeState: _controlsExpanded
                ? CrossFadeState.showFirst
                : CrossFadeState.showSecond,
            secondChild: const SizedBox(width: double.infinity, height: 0),
            firstChild: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 8),
                  child: TextField(
                    controller: _searchCtrl,
                    textInputAction: TextInputAction.search,
                    onSubmitted: _runSearch,
                    decoration: InputDecoration(
                      hintText:
                          'Cari lagu, band, atau tempel link playlist YouTube...',
                      prefixIcon: const Icon(Icons.search_rounded),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            tooltip: 'Tempel Link YouTube',
                            icon: Icon(
                              Icons.content_paste_rounded,
                              size: 20,
                              color: AppColors.subtext(context),
                            ),
                            onPressed: () async {
                              final clip =
                                  await Clipboard.getData('text/plain');
                              if (!mounted) return;
                              final text = clip?.text?.trim() ?? '';
                              if (text.isNotEmpty) {
                                _searchCtrl.text = text;
                                await _runSearch(text);
                              }
                            },
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.arrow_forward_rounded,
                              color: AppColors.spotifyGreen,
                            ),
                            onPressed: () => _runSearch(_searchCtrl.text),
                          ),
                        ],
                      ),
                      filled: true,
                      fillColor: AppColors.elevated(context),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: Colors.black.withValues(alpha: 0.12),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(
                          color: Colors.black.withValues(alpha: 0.10),
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: AppColors.netflixRed,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  height: 36,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _quickQueries.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (_, i) {
                      final q = _quickQueries[i];
                      return ActionChip(
                        label: Text(q, style: const TextStyle(fontSize: 11.5)),
                        onPressed: () {
                          _searchCtrl.text = q;
                          _runSearch(q);
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 8),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      for (final tab in [
                        ('Semua', 'Semua'),
                        ('Video', 'Lagu & Video (${_results.length})'),
                        ('Shorts', 'Shorts (${_shorts.length})'),
                        ('Playlist', 'Playlist (${_playlists.length})'),
                      ])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            label: Text(
                              tab.$2,
                              style: TextStyle(
                                fontSize: 11.5,
                                fontWeight: _activeTab == tab.$1
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                                color: _activeTab == tab.$1
                                    ? Colors.white
                                    : Theme.of(context).colorScheme.onSurface,
                              ),
                            ),
                            selected: _activeTab == tab.$1,
                            onSelected: (_) =>
                                setState(() => _activeTab = tab.$1),
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
          if (_isSearching)
            const LinearProgressIndicator(color: AppColors.netflixRed),
          Consumer<MusicProvider>(
            builder: (ctx, music, _) {
              if (!music.isDownloadingYouTube) return const SizedBox.shrink();
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 4, 16, 6),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.spotifyGreen.withValues(alpha: 0.35),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.downloading_rounded,
                          size: 16,
                          color: AppColors.spotifyGreen,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Mengunduh: ${music.ytDownloadLabel ?? 'Audio YouTube'}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        Text(
                          '${(music.ytDownloadProgress * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w800,
                            color: AppColors.spotifyGreen,
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          onTap: music.cancelYouTubeDownload,
                          child: const Icon(Icons.close_rounded, size: 16),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: music.ytDownloadProgress > 0
                            ? music.ytDownloadProgress
                            : null,
                        minHeight: 4,
                        backgroundColor: Colors.black.withValues(alpha: 0.08),
                        valueColor: const AlwaysStoppedAnimation<Color>(
                          AppColors.spotifyGreen,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Consumer<MusicProvider>(
            builder: (ctx, music, _) {
              final count = music.autoSyncYouTubePlaylists.length;
              if (count == 0 || music.isDownloadingYouTube) {
                return const SizedBox.shrink();
              }
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.isDark(context)
                        ? Colors.white.withValues(alpha: 0.08)
                        : Colors.black.withValues(alpha: 0.06),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.sync_rounded,
                      size: 16,
                      color: AppColors.spotifyGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '$count Playlist Auto-Sync tersimpan',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.spotifyGreen,
                      ),
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(ctx);
                        final synced =
                            await music.syncAllAutoSyncYouTubePlaylists();
                        if (!ctx.mounted) return;
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              'Sinkronisasi selesai: $synced lagu diperiksa/disimpan.',
                            ),
                          ),
                        );
                      },
                      child: const Text(
                        'Sinkronkan',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          Consumer<MusicProvider>(
            builder: (ctx, music, _) {
              final folders = music.youTubeOfflineFolders;
              if (folders.isEmpty) return const SizedBox.shrink();
              final totalSongs =
                  folders.fold<int>(0, (sum, g) => sum + g.trackCount);
              return Container(
                margin: const EdgeInsets.fromLTRB(16, 2, 16, 6),
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: AppColors.spotifyGreen.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.spotifyGreen.withValues(alpha: 0.32),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.offline_pin_rounded,
                      size: 17,
                      color: AppColors.spotifyGreen,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'YouTube Offline: $totalSongs lagu di ${folders.length} folder',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton(
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        foregroundColor: AppColors.spotifyGreen,
                      ),
                      onPressed: () {
                        final allYtTracks =
                            folders.expand((f) => f.tracks).toList();
                        if (allYtTracks.isNotEmpty) {
                          music.playTrackList(allYtTracks);
                        }
                      },
                      child: const Text(
                        'Putar Offline',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _error!,
                      style: const TextStyle(
                        color: AppColors.netflixRed,
                        fontSize: 12.5,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: () => _runSearch(
                      _searchCtrl.text.trim().isEmpty
                          ? _quickQueries.first
                          : _searchCtrl.text,
                    ),
                    child: const Text('Coba Lagi'),
                  ),
                ],
              ),
            ),
          Expanded(
            child: _results.isEmpty &&
                    _playlists.isEmpty &&
                    _shorts.isEmpty &&
                    !_isSearching
                ? Center(
                    child: Text(
                      'Ketik judul lagu, artis, atau playlist YouTube.',
                      style: TextStyle(color: AppColors.subtext(context)),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 120),
                    children: [
                      const PlacementAdBanner(
                        placement: 'youtube_feed',
                        padding: EdgeInsets.only(bottom: 10),
                      ),
                      if (showPlaylists && _playlists.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            'Playlist YouTube',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 14,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        if (_activeTab == 'Semua')
                          SizedBox(
                            height: 152,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _playlists.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (_, idx) => _PlaylistCompactCard(
                                playlist: _playlists[idx],
                                onTap: () => _openPlaylist(_playlists[idx]),
                              ),
                            ),
                          )
                        else
                          for (final pl in _playlists)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _PlaylistListTile(
                                playlist: pl,
                                onTap: () => _openPlaylist(pl),
                              ),
                            ),
                        const SizedBox(height: 14),
                      ],
                      if (showShorts && _shorts.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                color: AppColors.netflixRed,
                                size: 20,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                'YouTube Shorts',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (_activeTab == 'Semua')
                          SizedBox(
                            height: 252,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _shorts.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (_, idx) => SizedBox(
                                width: 142,
                                child: _buildShortCard(_shorts[idx]),
                              ),
                            ),
                          )
                        else
                          LayoutBuilder(
                            builder: (_, box) {
                              final w = box.maxWidth;
                              final cols = w >= 1100
                                  ? 6
                                  : (w >= 760 ? 4 : (w >= 480 ? 3 : 2));
                              const spacing = 12.0;
                              final cardW =
                                  (w - spacing * (cols - 1)) / cols;
                              return Wrap(
                                spacing: spacing,
                                runSpacing: 14,
                                children: [
                                  for (final s in _shorts)
                                    SizedBox(
                                      width: cardW,
                                      height: cardW * 1.72,
                                      child: _buildShortCard(s),
                                    ),
                                ],
                              );
                            },
                          ),
                        const SizedBox(height: 16),
                      ],
                      if (showVideos && _results.isNotEmpty) ...[
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text(
                            'Video & Musik',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                        ),
                        LayoutBuilder(
                          builder: (gridCtx, gridBox) {
                            final w = gridBox.maxWidth;
                            final cols = w >= 1180
                                ? 4
                                : (w >= 820 ? 3 : (w >= 540 ? 2 : 1));
                            const spacing = 14.0;
                            final cardW =
                                (w - spacing * (cols - 1)) / cols;
                            return Wrap(
                              spacing: spacing,
                              runSpacing: 16,
                              children: [
                                for (int i = 0; i < _results.length; i++)
                                  SizedBox(
                                    width: cardW,
                                    child: _buildVideoCard(_results[i], i),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                      if (showVideos && _similarVideos.isNotEmpty) ...[
                        const SizedBox(height: 22),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.auto_awesome_rounded,
                                size: 18,
                                color: AppColors.netflixRed,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Video Serupa & Rekomendasi',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 15,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                        LayoutBuilder(
                          builder: (simCtx, simBox) {
                            final w = simBox.maxWidth;
                            final cols = w >= 1180
                                ? 4
                                : (w >= 820 ? 3 : (w >= 540 ? 2 : 1));
                            const spacing = 14.0;
                            final cardW = (w - spacing * (cols - 1)) / cols;
                            return Wrap(
                              spacing: spacing,
                              runSpacing: 16,
                              children: [
                                for (int i = 0; i < _similarVideos.length; i++)
                                  SizedBox(
                                    width: cardW,
                                    child: _buildVideoCard(
                                      _similarVideos[i],
                                      i,
                                      sourceList: _similarVideos,
                                    ),
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildShortCard(NewTubeItem item) {
    final isLoading = _loadingItemId == item.videoId;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _playItem(
        item,
        asVideo: true,
        overrideSourceList: _shorts,
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              item.thumbnailUrl,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                color: AppColors.darkNav,
                child: const Icon(
                  Icons.bolt_rounded,
                  color: AppColors.netflixRed,
                  size: 36,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.78),
                  ],
                  stops: const [0.45, 1.0],
                ),
              ),
            ),
            Positioned(
              top: 8,
              left: 8,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.netflixRed,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'SHORTS',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 0.5,
                  ),
                ),
              ),
            ),
            if (isLoading)
              const Center(
                child: CircularProgressIndicator(color: Colors.white),
              ),
            Positioned(
              left: 8,
              right: 8,
              bottom: 8,
              child: Text(
                item.title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoCard(
    NewTubeItem item,
    int index, {
    List<NewTubeItem>? sourceList,
  }) {
    final isLoadingThis = _loadingItemId == item.videoId;
    final authorInitial = item.author.trim().isNotEmpty
        ? item.author.trim()[0].toUpperCase()
        : 'Y';
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => _playItem(
        item,
        asVideo: _defaultVideoMode,
        itemIndex: index,
        overrideSourceList: sourceList,
      ),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.elevated(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.isDark(context)
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.08),
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    item.thumbnailUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Container(
                      color: AppColors.card(context),
                      child: const Icon(
                        Icons.smart_display_rounded,
                        color: AppColors.netflixRed,
                        size: 40,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 8,
                    bottom: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.84),
                        borderRadius: BorderRadius.circular(5),
                      ),
                      child: Text(
                        item.formattedDuration,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: 15,
                        backgroundColor: AppColors.netflixRed,
                        child: Text(
                          authorInitial,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 13,
                                height: 1.25,
                                color: AppColors.text(context),
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              item.author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: AppColors.subtext(context),
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (isLoadingThis)
                    const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.spotifyGreen,
                      ),
                    )
                  else
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        _NewTubeChipBtn(
                          icon: Icons.headphones_rounded,
                          label: 'Audio',
                          color: AppColors.spotifyGreen,
                          onTap: () => _playItem(
                            item,
                            asVideo: false,
                            itemIndex: index,
                            overrideSourceList: sourceList,
                          ),
                        ),
                        _NewTubeChipBtn(
                          icon: Icons.ondemand_video_rounded,
                          label: 'Video',
                          color: AppColors.netflixRed,
                          onTap: () => _playItem(
                            item,
                            asVideo: true,
                            itemIndex: index,
                            overrideSourceList: sourceList,
                          ),
                        ),
                        _NewTubeChipBtn(
                          icon: Icons.playlist_add_rounded,
                          label: 'Antre',
                          color: AppColors.neonCyan,
                          onTap: () => _playItem(
                            item,
                            asVideo: false,
                            queueOnly: true,
                          ),
                        ),
                        Builder(
                          builder: (ctx) {
                            final music = ctx.watch<MusicProvider>();
                            final isDone =
                                music.isYouTubeVideoDownloaded(item.videoId);
                            final isBusy =
                                music.isYouTubeVideoDownloading(item.videoId);
                            return Wrap(
                              spacing: 6,
                              children: [
                                _NewTubeChipBtn(
                                  icon: isDone
                                      ? Icons.download_done_rounded
                                      : (isBusy
                                          ? Icons.downloading_rounded
                                          : Icons.download_rounded),
                                  label: isDone
                                      ? 'Offline'
                                      : (isBusy ? 'Mengunduh...' : 'Unduh'),
                                  color: isDone
                                      ? const Color(0xFF1D8F52)
                                      : AppColors.neonPurple,
                                  onTap: () async {
                                    if (isBusy || isDone) return;
                                    final messenger = ScaffoldMessenger.of(ctx);
                                    final ok =
                                        await music.downloadNewTubeTrack(item);
                                    if (!ctx.mounted) return;
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          ok
                                              ? 'Disimpan ke Direktori "Lagu Offline": ${item.title}'
                                              : (music.lastError ??
                                                  'Gagal mengunduh "${item.title}".'),
                                        ),
                                      ),
                                    );
                                  },
                                ),
                                if (isDone)
                                  _NewTubeChipBtn(
                                    icon: Icons.delete_outline_rounded,
                                    label: 'Hapus',
                                    color: AppColors.netflixRed,
                                    onTap: () async {
                                      final messenger =
                                          ScaffoldMessenger.of(ctx);
                                      final ok = await music
                                          .deleteDownloadedYouTubeByVideoId(
                                        item.videoId,
                                      );
                                      if (!ctx.mounted) return;
                                      messenger.showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            ok
                                                ? 'File dihapus: ${item.title}'
                                                : 'Gagal menghapus file.',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistCompactCard extends StatelessWidget {
  final NewTubePlaylistItem playlist;
  final VoidCallback onTap;

  const _PlaylistCompactCard({
    required this.playlist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        width: 168,
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.isDark(context)
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(14)),
              child: Stack(
                children: [
                  if (playlist.thumbnailUrl.isNotEmpty)
                    Image.network(
                      playlist.thumbnailUrl,
                      width: 168,
                      height: 88,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => _plFallback(context),
                    )
                  else
                    _plFallback(context),
                  Positioned(
                    right: 6,
                    bottom: 6,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.82),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.playlist_play_rounded,
                            size: 14,
                            color: AppColors.spotifyGreen,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            playlist.videoCountText,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(9, 7, 9, 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playlist.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 12.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    playlist.author,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textSecondary,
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
  }

  Widget _plFallback(BuildContext context) {
    return Container(
      width: 168,
      height: 88,
      color: AppColors.elevated(context),
      child: const Icon(
        Icons.queue_music_rounded,
        color: AppColors.spotifyGreen,
        size: 32,
      ),
    );
  }
}

class _PlaylistListTile extends StatelessWidget {
  final NewTubePlaylistItem playlist;
  final VoidCallback onTap;

  const _PlaylistListTile({
    required this.playlist,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: AppColors.isDark(context)
                ? Colors.white.withValues(alpha: 0.08)
                : Colors.black.withValues(alpha: 0.06),
          ),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: playlist.thumbnailUrl.isNotEmpty
                  ? Image.network(
                      playlist.thumbnailUrl,
                      width: 96,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 96,
                        height: 60,
                        color: AppColors.elevated(context),
                        child: const Icon(Icons.queue_music_rounded),
                      ),
                    )
                  : Container(
                      width: 96,
                      height: 60,
                      color: AppColors.elevated(context),
                      child: const Icon(Icons.queue_music_rounded),
                    ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    playlist.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 13.5,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${playlist.author} • ${playlist.videoCountText}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: AppColors.subtext(context),
                      fontSize: 11.5,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Unduh Playlist ke Direktori',
              icon: const Icon(
                Icons.download_for_offline_rounded,
                color: AppColors.spotifyGreen,
              ),
              onPressed: () async {
                final music = context.read<MusicProvider>();
                final messenger = ScaffoldMessenger.of(context);
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      'Mulai mengunduh playlist "${playlist.title}"...',
                    ),
                  ),
                );
                final count = await music.downloadNewTubePlaylist(playlist);
                if (!context.mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(
                      count > 0
                          ? '$count lagu disimpan ke Direktori "${playlist.title}"'
                          : (music.lastError ??
                              'Tidak ada lagu yang berhasil diunduh.'),
                    ),
                  ),
                );
              },
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    );
  }
}

class _YouTubePlaylistSheet extends StatefulWidget {
  final NewTubePlaylistItem playlist;
  final bool defaultVideoMode;

  const _YouTubePlaylistSheet({
    required this.playlist,
    required this.defaultVideoMode,
  });

  @override
  State<_YouTubePlaylistSheet> createState() => _YouTubePlaylistSheetState();
}

class _YouTubePlaylistSheetState extends State<_YouTubePlaylistSheet> {
  List<NewTubeItem> _items = const [];
  bool _loading = true;
  bool _isStartingPlay = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final list =
          await NewTubeService.fetchPlaylistVideos(widget.playlist.playlistId);
      if (!mounted) return;
      setState(() {
        _items = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = 'Gagal memuat playlist: $e';
        _loading = false;
      });
    }
  }

  Future<void> _playFromPlaylist(int index, {required bool asVideo}) async {
    if (_isStartingPlay || index < 0 || index >= _items.length) return;
    setState(() => _isStartingPlay = true);
    try {
      final item = _items[index];
      if (!asVideo) {
        final ok = await context
            .read<MusicProvider>()
            .playNewTubePlaylist(_items, initialIndex: index);
        if (!mounted) return;
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              ok
                  ? 'Memutar playlist: ${widget.playlist.title}'
                  : 'Gagal memutar stream dari playlist ini.',
            ),
          ),
        );
      } else {
        final resolved = await NewTubeService.resolveVideoStream(item.videoId);
        if (!mounted) return;
        if (resolved == null) return;
        final track = item.toTrackItem(
          streamUrl: resolved.url,
          httpHeaders: resolved.headers,
          asVideo: true,
        );
        final videoTracks = List<TrackItem>.generate(
          _items.length,
          (i) => i == index
              ? track
              : _items[i].toTrackItem(
                  streamUrl:
                      'https://www.youtube.com/watch?v=${_items[i].videoId}',
                  asVideo: true,
                ),
        );
        Navigator.pop(context);
        await M3uPlaybackLauncher.playItemList(
          context,
          videoTracks,
          initialIndex: index,
          forceVideoPlayer: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isStartingPlay = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.78,
      maxChildSize: 0.94,
      minChildSize: 0.45,
      builder: (_, scrollCtrl) {
        return Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.playlist.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w900,
                            color: AppColors.text(context),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          '${widget.playlist.author} • ${_items.length} lagu',
                          style: TextStyle(
                            color: AppColors.subtext(context),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Builder(
                    builder: (ctx) {
                      final music = ctx.watch<MusicProvider>();
                      final isAutoSync = music.isYouTubePlaylistAutoSync(
                        widget.playlist.playlistId,
                      );
                      return IconButton(
                        tooltip: isAutoSync
                            ? 'Auto-Sync Aktif (Ketuk untuk Matikan)'
                            : 'Aktifkan Auto-Sync Playlist Offline',
                        style: IconButton.styleFrom(
                          backgroundColor: isAutoSync
                              ? AppColors.spotifyGreen.withValues(alpha: 0.18)
                              : AppColors.elevated(context),
                        ),
                        onPressed: () => music.toggleAutoSyncYouTubePlaylist(
                          widget.playlist,
                        ),
                        icon: Icon(
                          isAutoSync
                              ? Icons.sync_rounded
                              : Icons.sync_disabled_rounded,
                          color: isAutoSync
                              ? AppColors.spotifyGreen
                              : AppColors.subtext(context),
                        ),
                      );
                    },
                  ),
                  const SizedBox(width: 6),
                  IconButton(
                    tooltip: 'Unduh Playlist Offline',
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.elevated(context),
                    ),
                    onPressed: _items.isEmpty ||
                            context.watch<MusicProvider>().isDownloadingYouTube
                        ? null
                        : () async {
                            final music = context.read<MusicProvider>();
                            final messenger = ScaffoldMessenger.of(context);
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Mengunduh ${_items.length} lagu ke folder "${widget.playlist.title}"...',
                                ),
                              ),
                            );
                            final count = await music.downloadNewTubePlaylist(
                              widget.playlist,
                              _items,
                            );
                            if (!mounted) return;
                            messenger.showSnackBar(
                              SnackBar(
                                content: Text(
                                  count > 0
                                      ? '$count lagu tersimpan di Direktori "${widget.playlist.title}"'
                                      : (music.lastError ??
                                          'Gagal mengunduh playlist.'),
                                ),
                              ),
                            );
                          },
                    icon: const Icon(
                      Icons.download_for_offline_rounded,
                      color: AppColors.spotifyGreen,
                    ),
                  ),
                  const SizedBox(width: 6),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.spotifyGreen,
                      foregroundColor: Colors.white,
                    ),
                    onPressed: _items.isEmpty || _isStartingPlay
                        ? null
                        : () => _playFromPlaylist(0, asVideo: false),
                    icon: _isStartingPlay
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.play_arrow_rounded),
                    label: const Text(
                      'Putar Semua',
                      style: TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: AppColors.highlight(context)),
            Expanded(
              child: _loading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.spotifyGreen,
                      ),
                    )
                  : _error != null
                      ? Center(child: Text(_error!))
                      : ListView.builder(
                          controller: scrollCtrl,
                          itemCount: _items.length,
                          itemBuilder: (_, i) {
                            final item = _items[i];
                            return ListTile(
                              leading: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  item.thumbnailUrl,
                                  width: 64,
                                  height: 44,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Container(
                                    width: 64,
                                    height: 44,
                                    color: AppColors.elevated(context),
                                    child: const Icon(Icons.music_note_rounded),
                                  ),
                                ),
                              ),
                              title: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: AppColors.text(context),
                                ),
                              ),
                              subtitle: Text(
                                '${item.author} • ${item.formattedDuration}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: AppColors.subtext(context),
                                  fontSize: 11.5,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Builder(
                                    builder: (ctx) {
                                      final music = ctx.watch<MusicProvider>();
                                      final isDone = music
                                          .isYouTubeVideoDownloaded(item.videoId);
                                      final isBusy = music
                                          .isYouTubeVideoDownloading(
                                              item.videoId);
                                      return IconButton(
                                        tooltip: isDone
                                            ? 'Sudah Offline'
                                            : 'Unduh Lagu',
                                        icon: Icon(
                                          isDone
                                              ? Icons.download_done_rounded
                                              : (isBusy
                                                  ? Icons.downloading_rounded
                                                  : Icons.download_rounded),
                                          color: isDone
                                              ? const Color(0xFF1D8F52)
                                              : AppColors.spotifyGreen,
                                          size: 20,
                                        ),
                                        onPressed: isBusy
                                            ? null
                                            : () => music
                                                .downloadNewTubeTrack(item),
                                      );
                                    },
                                  ),
                                  IconButton(
                                    icon: const Icon(
                                      Icons.ondemand_video_rounded,
                                      color: AppColors.netflixRed,
                                      size: 20,
                                    ),
                                    onPressed: () =>
                                        _playFromPlaylist(i, asVideo: true),
                                  ),
                                ],
                              ),
                              onTap: () => _playFromPlaylist(
                                i,
                                asVideo: widget.defaultVideoMode,
                              ),
                            );
                          },
                        ),
            ),
          ],
        );
      },
    );
  }
}

class _ModeTogglePill extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ModeTogglePill({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.spotifyGreen : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 14,
              color: selected ? Colors.white : AppColors.text(context),
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : AppColors.text(context),
                fontSize: 11.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NewTubeChipBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _NewTubeChipBtn({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 10.5,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
