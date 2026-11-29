import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../models/music_models.dart';
import '../services/backend_api_service.dart';
import '../services/lyrics_service.dart';
import '../theme/app_theme.dart';
import '../widgets/backend_cloud_section.dart';
import '../widgets/store_management_sheets.dart';

/// Returns true only for store categories that support live music / karaoke menu (`resto`, `coffeeshop`).
bool isKaraokeMenuSupportedStore(String storeType) {
  final normalized = storeType.trim().toLowerCase();
  return normalized == 'resto' || normalized == 'coffeeshop';
}

/// Shopee-style Store Profile page showing full store info, interactive map location,
/// all products with search & category filters, table booking (coffeeshop),
/// and 2-way chat with the store owner for registered users.
class StoreProfileScreen extends StatefulWidget {
  const StoreProfileScreen({super.key, required this.initialStore});

  final Map<String, dynamic> initialStore;

  static Future<void> show(
    BuildContext context,
    Map<String, dynamic> store,
  ) async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => StoreProfileScreen(initialStore: store),
      ),
    );
  }

  @override
  State<StoreProfileScreen> createState() => _StoreProfileScreenState();
}

class _StoreProfileScreenState extends State<StoreProfileScreen> {
  final _api = BackendApiService.instance;
  final _searchCtrl = TextEditingController();

  late Map<String, dynamic> _store;
  bool _loadingDetail = true;
  bool _isLoggedIn = false;
  String _selectedCategory = 'Semua';
  String _query = '';
  String? _lastOrderCode;
  final Map<int, int> _cart = {};

  int get _cartCount => _cart.values.fold(0, (sum, q) => sum + q);

  double get _cartSubtotal {
    var total = 0.0;
    for (final p in _allProducts) {
      final pid = (p['id'] as num?)?.toInt();
      if (pid == null) continue;
      final q = _cart[pid] ?? 0;
      if (q > 0) {
        total += ((p['price'] as num?)?.toDouble() ?? 0.0) * q;
      }
    }
    return total;
  }

  void _updateCart(int productId, int delta) {
    setState(() {
      final next = (_cart[productId] ?? 0) + delta;
      if (next <= 0) {
        _cart.remove(productId);
      } else {
        _cart[productId] = next.clamp(1, 100);
      }
    });
  }

  Future<void> _openCheckoutSheet() async {
    if (_cart.isEmpty) return;
    if (!_isLoggedIn) {
      await showCloudAuthDialog(context);
      if (!mounted) return;
      final acc = await _api.getAccountState();
      if (!mounted) return;
      setState(() => _isLoggedIn = acc.isLoggedIn);
      if (!acc.isLoggedIn) return;
    }

    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;

    final enableModifiers = _store['enable_menu_modifiers'] != false;
    final modifierOptions = (_store['menu_modifiers'] as List<dynamic>? ??
            const ['Hot', 'Ice', 'Less Sugar', 'Normal Sugar', 'Extra Shot'])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();

    final ord = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.elevated(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _StoreCheckoutSheet(
        slug: slug,
        cart: Map<int, int>.from(_cart),
        cartCount: _cartCount,
        cartSubtotal: _cartSubtotal,
        enableModifiers: enableModifiers,
        modifierOptions: modifierOptions,
      ),
    );
    if (!mounted || ord == null) return;
    setState(() {
      _cart.clear();
      _lastOrderCode = ord['order_code']?.toString();
    });
    await showDialog<void>(
      context: context,
      builder: (dCtx) => AlertDialog(
        scrollable: true,
        backgroundColor: AppColors.elevated(dCtx),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Text(
          'Pesanan Masuk Antrean POS!',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.text(dCtx),
          ),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Kode Order: ${ord['order_code'] ?? '-'}',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.text(dCtx),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Total Bayar: Rp ${ord['total_amount'] ?? 0}',
                style: TextStyle(
                  color: AppColors.subtext(dCtx),
                ),
              ),
              if (ord['qris_image_url'] != null &&
                  ord['qris_image_url'].toString().isNotEmpty) ...[
                const SizedBox(height: 12),
                const Text('Scan QRIS Toko untuk bayar:'),
                const SizedBox(height: 8),
                Center(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.network(
                      ord['qris_image_url'].toString(),
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _store = Map<String, dynamic>.from(widget.initialStore);
    unawaited(_loadFullStore());
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFullStore() async {
    final slug = _store['slug']?.toString() ?? '';
    final results = await Future.wait([
      _api.getAccountState(),
      if (slug.isNotEmpty) _api.fetchStoreDetail(slug) else Future.value(null),
    ]);
    if (!mounted) return;
    final acc = results[0] as ({String? email, String? name, bool isLoggedIn});
    final detail = results[1] as Map<String, dynamic>?;
    setState(() {
      _isLoggedIn = acc.isLoggedIn;
      if (detail != null) _store = detail;
      _loadingDetail = false;
    });
  }

  List<Map<String, dynamic>> get _allProducts => (_store['products'] as List?)
          ?.whereType<Map>()
          .map((e) => Map<String, dynamic>.from(e))
          .toList() ??
      const <Map<String, dynamic>>[];

  List<String> get _categories {
    final set = <String>{'Semua'};
    for (final p in _allProducts) {
      final cat = p['category']?.toString().trim() ?? '';
      if (cat.isNotEmpty) set.add(cat);
    }
    return set.toList();
  }

  List<Map<String, dynamic>> get _filteredProducts {
    final q = _query.trim().toLowerCase();
    return _allProducts.where((p) {
      if (_selectedCategory != 'Semua' &&
          (p['category']?.toString().trim() ?? '') != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        final name = (p['name']?.toString() ?? '').toLowerCase();
        final cat = (p['category']?.toString() ?? '').toLowerCase();
        return name.contains(q) || cat.contains(q);
      }
      return true;
    }).toList();
  }

  Future<void> _openWifiDialog() async {
    final ssid = _store['wifi_ssid']?.toString() ?? '';
    final pass = _store['wifi_password']?.toString() ?? '';
    final qrPayload = 'WIFI:T:WPA;S:$ssid;P:$pass;;';
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.elevated(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 360),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Wi-Fi Pengunjung',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text(ctx),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: SizedBox(
                      width: 180,
                      height: 180,
                      child: QrImageView(
                        data: qrPayload,
                        size: 180,
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Nama Wi-Fi (SSID): $ssid',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text(ctx),
                  ),
                ),
                if (pass.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Password: $pass',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: AppColors.subtext(ctx)),
                  ),
                ],
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (pass.isNotEmpty)
                      TextButton(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: pass));
                          if (!ctx.mounted) return;
                          ScaffoldMessenger.of(ctx).showSnackBar(
                            const SnackBar(
                              content: Text('Password Wi-Fi disalin.'),
                            ),
                          );
                        },
                        child: const Text('Salin Password'),
                      ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.spotifyGreen,
                        foregroundColor: AppColors.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Tutup'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _openWaiterCallDialog() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;

    final res = await showDialog<({String? error})>(
      context: context,
      builder: (_) => _WaiterCallDialog(slug: slug),
    );
    if (!mounted || res == null) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.error ?? 'Panggilan meja dikirim ke kasir/pelayan!',
        ),
      ),
    );
  }

  Future<void> _openOrderTrackerDialog() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;

    await showDialog<void>(
      context: context,
      builder: (_) => _OrderTrackerDialog(
        slug: slug,
        initialCode: _lastOrderCode,
      ),
    );
  }

  Future<void> _openJukeboxQueueSheet() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;
    final initialQueue = (_store['jukebox_queue'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.elevated(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _JukeboxQueueSheet(
        slug: slug,
        initialQueue: initialQueue,
        onRefreshQueue: () async {
          await _loadFullStore();
          if (!mounted) return null;
          return (_store['jukebox_queue'] as List<dynamic>? ?? const [])
              .whereType<Map<String, dynamic>>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList();
        },
      ),
    );
  }

  Future<void> _openStoreMapDialog() async {
    final lat = (_store['latitude'] as num?)?.toDouble();
    final lng = (_store['longitude'] as num?)?.toDouble();
    if (lat == null || lng == null) return;
    final addr = _store['address']?.toString() ?? '';
    final mapsUrl = 'https://maps.google.com/?q=$lat,$lng';

    const zoom = 15;
    final n = math.pow(2, zoom).toInt();
    final exactTileX = ((lng + 180.0) / 360.0) * n;
    final clampedLat = lat.clamp(-85.0, 85.0);
    final latRad = clampedLat * math.pi / 180.0;
    final exactTileY =
        (1.0 - math.log(math.tan(latRad) + 1.0 / math.cos(latRad)) / math.pi) /
            2.0 *
            n;
    final cx = exactTileX.floor();
    final cy = exactTileY.floor();
    final fx = exactTileX - cx;
    final fy = exactTileY - cy;

    FocusManager.instance.primaryFocus?.unfocus();
    await showDialog<void>(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: AppColors.elevated(ctx),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.location_on_rounded, color: AppColors.errorColor(ctx)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Lokasi ${_store['name'] ?? 'Toko'}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text(ctx),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                if (addr.isNotEmpty) ...[
                  Text(
                    addr,
                    style: TextStyle(fontSize: 12, color: AppColors.subtext(ctx)),
                  ),
                  const SizedBox(height: 12),
                ],
                SizedBox(
                  height: math.min(240.0, MediaQuery.sizeOf(ctx).height * 0.36),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: LayoutBuilder(
                      builder: (_, box) {
                        const tileSize = 256.0;
                        final ox = box.maxWidth / 2 - fx * tileSize;
                        final oy = box.maxHeight / 2 - fy * tileSize;
                        return Stack(
                          children: [
                            Container(color: AppColors.darkSurface),
                            for (int dx = -1; dx <= 1; dx++)
                              for (int dy = -1; dy <= 1; dy++)
                                Positioned(
                                  left: ox + dx * tileSize,
                                  top: oy + dy * tileSize,
                                  width: tileSize,
                                  height: tileSize,
                                  child: Image.network(
                                    'https://tile.openstreetmap.org/$zoom/${(cx + dx) % n}/${(cy + dy).clamp(0, n - 1)}.png',
                                    headers: const {
                                      'User-Agent':
                                          'MediaCenterApp/1.13 (https://mediacenter.ordr.my.id)',
                                    },
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Container(
                                      color: AppColors.darkElevated,
                                    ),
                                  ),
                                ),
                            Center(
                              child: Padding(
                                padding: const EdgeInsets.only(bottom: 32),
                                child: Icon(
                                  Icons.location_on_rounded,
                                  color: AppColors.errorColor(ctx),
                                  size: 40,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SelectableText(
                  'GPS: ${lat.toStringAsFixed(6)}, ${lng.toStringAsFixed(6)}',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.subtext(ctx),
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(ctx).pop(),
                      child: const Text('Tutup'),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.spotifyGreen,
                        foregroundColor: AppColors.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        unawaited(
                          SharePlus.instance.share(
                            ShareParams(uri: Uri.parse(mapsUrl)),
                          ),
                        );
                      },
                      icon: const Icon(Icons.share_rounded, size: 16),
                      label: const Text('Bagikan Google Maps'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAmenityPill(
    BuildContext context, {
    IconData? icon,
    Color? iconColor,
    required String label,
    FontWeight fontWeight = FontWeight.w500,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: iconColor ?? AppColors.subtext(context)),
            const SizedBox(width: 6),
          ],
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: fontWeight,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionPill(
    BuildContext context, {
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    final textColor = AppColors.text(context);
    return Material(
      color: AppColors.card(context),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: textColor),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textColor,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStoreKaraokeCard(
    BuildContext context, {
    required Color surfaceColor,
    required Color textColor,
    required Color subtextColor,
  }) {
    final title = _store['now_playing_title']?.toString().trim() ?? '';
    final artist = _store['now_playing_artist']?.toString().trim() ?? '';
    final hasSong = title.isNotEmpty;

    final karaokeButton = FilledButton.icon(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.spotifyGreen,
        foregroundColor: AppColors.onAccent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      onPressed: hasSong
          ? () {
              showModalBottomSheet<void>(
                context: context,
                isScrollControlled: true,
                backgroundColor: Colors.transparent,
                builder: (_) => _StoreKaraokeSheet(
                  storeName: _store['name']?.toString() ?? 'Toko',
                  title: title,
                  artist: artist,
                ),
              );
            }
          : null,
      icon: const Icon(Icons.lyrics_rounded, size: 16),
      label: const Text(
        'Karaoke',
        maxLines: 1,
        softWrap: false,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
      ),
    );

    final refreshButton = IconButton(
      tooltip: 'Refresh Lagu Toko',
      onPressed: _loadFullStore,
      icon: Icon(Icons.refresh_rounded, size: 20, color: subtextColor),
    );

    final headerInfo = Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Karaoke Lagu Toko',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 14,
              color: textColor,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            hasSong
                ? (artist.isNotEmpty ? '$title — $artist' : title)
                : 'Belum ada lagu yang sedang diputar toko.',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: subtextColor),
          ),
        ],
      ),
    );

    final micIcon = Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: AppColors.spotifyGreen.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(
        Icons.mic_rounded,
        color: AppColors.spotifyGreen,
        size: 22,
      ),
    );

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: LayoutBuilder(
        builder: (ctx, box) {
          final isCompact = box.maxWidth < 310 ||
              MediaQuery.textScalerOf(ctx).scale(12) > 14;
          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    micIcon,
                    const SizedBox(width: 12),
                    headerInfo,
                    refreshButton,
                  ],
                ),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: karaokeButton,
                ),
              ],
            );
          }
          return Row(
            children: [
              micIcon,
              const SizedBox(width: 12),
              headerInfo,
              refreshButton,
              const SizedBox(width: 4),
              karaokeButton,
            ],
          );
        },
      ),
    );
  }

  Widget _buildProductCard(
    BuildContext context,
    Map<String, dynamic> p, {
    required String slug,
    required String storeType,
    required bool isCoffeeshop,
    required Color elevatedColor,
    required Color cardColor,
    required Color textColor,
    required Color subtextColor,
    required Color mutedColor,
    required Color subtleBorder,
  }) {
    final rawAttrs = p['attributes'];
    final attrs = rawAttrs is Map
        ? Map<String, dynamic>.from(rawAttrs)
        : const <String, dynamic>{};
    final isRental = storeType == 'rental_kendaraan';
    final isHomestay = storeType == 'homestay';
    final specs = <String>[
      if (isRental) ...[
        if (attrs['vehicle_type'] != null) attrs['vehicle_type'].toString(),
        if (attrs['transmission'] != null) attrs['transmission'].toString(),
        if (attrs['fuel_type'] != null) attrs['fuel_type'].toString(),
        if (attrs['seats'] != null) '${attrs['seats']} Kursi',
        if (attrs['year'] != null && attrs['year'].toString().isNotEmpty)
          'Thn ${attrs['year']}',
        attrs['with_driver'] == true ? 'Dengan Sopir' : 'Lepas Kunci',
      ] else if (isHomestay) ...[
        if (attrs['property_type'] != null) attrs['property_type'].toString(),
        if (attrs['bedrooms'] != null) '${attrs['bedrooms']} KT',
        if (attrs['bathrooms'] != null) '${attrs['bathrooms']} KM',
        if (attrs['furnished'] == true) 'Full Furnished',
        if (attrs['facilities'] != null &&
            attrs['facilities'].toString().isNotEmpty)
          attrs['facilities'].toString(),
      ],
    ];

    final pid = (p['id'] as num?)?.toInt();
    final canOrder = pid != null && _store['is_open'] != false;
    final qty = pid != null ? (_cart[pid] ?? 0) : 0;
    final rawCat = p['category']?.toString().trim() ?? '';
    final displayCat = rawCat.isEmpty ? 'Umum' : rawCat;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: elevatedColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: subtleBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 88,
            width: double.infinity,
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isCoffeeshop
                  ? Icons.coffee_rounded
                  : Icons.inventory_2_outlined,
              size: 32,
              color: subtextColor,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            displayCat.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: mutedColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            p['name']?.toString() ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: textColor,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Rp ${p['price'] ?? 0} / ${p['unit'] ?? 'pcs'}',
            style: const TextStyle(
              color: AppColors.spotifyGreen,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          if (!isRental && !isHomestay)
            Text(
              'Stok: ${p['stock'] ?? 0}',
              style: TextStyle(
                color: subtextColor,
                fontSize: 12,
              ),
            )
          else ...[
            if (specs.isNotEmpty) ...[
              Text(
                specs.join(' • '),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: subtextColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Text(
              'Unit tersedia: ${p['stock'] ?? 0}',
              style: TextStyle(
                color: subtextColor,
                fontSize: 12,
              ),
            ),
          ],
          const Spacer(),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Material(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(10),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: () {
                      if (slug.isNotEmpty && pid != null) {
                        unawaited(
                          _api.trackStoreView(slug, productId: pid),
                        );
                      }
                      unawaited(
                        _openBuyerChat(
                          prefillMessage:
                              'Halo, apakah produk "${p['name']}" (Rp ${p['price']}) masih tersedia?',
                        ),
                      );
                    },
                    child: Container(
                      height: 36,
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Tanya',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: textColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              if (canOrder) ...[
                const SizedBox(width: 6),
                if (qty <= 0)
                  Expanded(
                    child: SizedBox(
                      height: 36,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.spotifyGreen,
                          foregroundColor: AppColors.onAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                        ),
                        onPressed: () => _updateCart(pid, 1),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            storeType == 'rental_kendaraan'
                                ? '+ Sewa'
                                : (storeType == 'homestay'
                                    ? '+ Booking'
                                    : '+ Beli'),
                            maxLines: 1,
                            softWrap: false,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                else
                  Container(
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.spotifyGreen.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _updateCart(pid, -1),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 8,
                            ),
                            child: Icon(
                              Icons.remove_rounded,
                              size: 16,
                              color: AppColors.spotifyGreen,
                            ),
                          ),
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(minWidth: 16),
                          child: Center(
                            child: Text(
                              '$qty',
                              maxLines: 1,
                              softWrap: false,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                color: textColor,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => _updateCart(pid, 1),
                          child: const Padding(
                            padding: EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 8,
                            ),
                            child: Icon(
                              Icons.add_rounded,
                              size: 16,
                              color: AppColors.spotifyGreen,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _openBuyerChat({String? prefillMessage}) async {
    if (!_isLoggedIn) {
      await showCloudAuthDialog(
        context,
        isRegister: false,
        onAuthSuccess: _loadFullStore,
      );
      if (!mounted) return;
      final acc = await _api.getAccountState();
      if (!mounted || !acc.isLoggedIn) return;
      setState(() => _isLoggedIn = true);
    }
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.elevated(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _BuyerStoreChatSheet(
        slug: _store['slug']?.toString() ?? '',
        storeName: _store['name']?.toString() ?? 'Toko',
        prefillMessage: prefillMessage,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);
    final mutedColor = AppColors.muted(context);
    final cardColor = AppColors.card(context);
    final elevatedColor = AppColors.elevated(context);
    final subtleBorder = AppColors.border(context);
    final statusColor = _store['is_open'] == false
        ? AppColors.errorColor(context)
        : AppColors.successColor(context);

    final name = _store['name']?.toString() ?? 'Toko';
    final slug = _store['slug']?.toString() ?? '';
    final storeType = _store['store_type']?.toString() ?? 'umum';
    final isCoffeeshop = storeType.toLowerCase() == 'coffeeshop';
    final address = _store['address']?.toString() ?? '';
    final hours = _store['opening_hours']?.toString() ?? '';
    final hasGps = _store['latitude'] != null && _store['longitude'] != null;
    final publicUrl =
        _store['public_url']?.toString() ?? 'https://mediacenter.ordr.my.id/$slug';
    final filtered = _filteredProducts;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.bg(context),
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: textColor),
        title: Text(
          name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: textColor,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Chat Pemilik Toko',
            icon: const Icon(Icons.chat_rounded, color: AppColors.spotifyGreen),
            onPressed: () => _openBuyerChat(),
          ),
          IconButton(
            tooltip: 'Bagikan Link Toko',
            icon: Icon(Icons.share_rounded, color: textColor),
            onPressed: () {
              unawaited(
                SharePlus.instance.share(
                  ShareParams(uri: Uri.parse(publicUrl)),
                ),
              );
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadFullStore,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            // Store Header Card (tonal elevation without heavy borders)
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: elevatedColor,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.spotifyGreen.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.spotifyGreen,
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 20,
                                      fontWeight: FontWeight.w700,
                                      height: 1.2,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: statusColor.withValues(alpha: 0.14),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    _store['is_open'] == false ? 'TUTUP' : 'BUKA',
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w700,
                                      color: statusColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              children: [
                                Text(
                                  storeType.toUpperCase(),
                                  style: TextStyle(
                                    color: mutedColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                if ((_store['rating_count'] as num? ?? 0) > 0)
                                  Text(
                                    '★ ${_store['rating_avg']} (${_store['rating_count']})',
                                    style: TextStyle(
                                      color: AppColors.warningColor(context),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                Text(
                                  '${_allProducts.length} Produk',
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  if (address.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 16,
                          color: subtextColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(
                              color: subtextColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (hours.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_rounded,
                          size: 16,
                          color: subtextColor,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Jam buka: $hours',
                            style: TextStyle(
                              color: subtextColor,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                  if (_store['enable_table_status'] != false &&
                      ((((_store['available_tables_count'] as num?)?.toInt() ?? 0) > 0) ||
                          _store['has_power_outlets'] == true ||
                          _store['has_smoking_area'] == true ||
                          (_store['table_status_note']?.toString() ?? '')
                              .trim()
                              .isNotEmpty)) ...[
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        if (((_store['available_tables_count'] as num?)?.toInt() ?? 0) > 0)
                          _buildAmenityPill(
                            context,
                            icon: Icons.table_bar_rounded,
                            iconColor: AppColors.successColor(context),
                            label: 'Sisa ${_store['available_tables_count']} Meja Kosong',
                            fontWeight: FontWeight.w600,
                          ),
                        if (_store['has_power_outlets'] == true)
                          _buildAmenityPill(
                            context,
                            icon: Icons.power_rounded,
                            iconColor: AppColors.infoColor(context),
                            label: 'Colokan Tersedia',
                          ),
                        if (_store['has_smoking_area'] == true)
                          _buildAmenityPill(
                            context,
                            icon: Icons.smoking_rooms_rounded,
                            iconColor: AppColors.warningColor(context),
                            label: 'Area Smoking',
                          ),
                        if ((_store['table_status_note']?.toString() ?? '')
                            .trim()
                            .isNotEmpty)
                          _buildAmenityPill(
                            context,
                            label: _store['table_status_note'].toString(),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.spotifyGreen,
                          foregroundColor: AppColors.onAccent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                        ),
                        onPressed: () => _openBuyerChat(),
                        icon: const Icon(Icons.chat_rounded, size: 16),
                        label: Text(
                          _isLoggedIn
                              ? 'Chat Pemilik Toko'
                              : 'Login untuk Chat Toko',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      if (_store['enable_order_tracking'] != false)
                        _buildActionPill(
                          context,
                          icon: Icons.local_shipping_outlined,
                          label: 'Lacak Pesanan',
                          onTap: _openOrderTrackerDialog,
                        ),
                      if (_store['enable_waiter_call'] != false)
                        _buildActionPill(
                          context,
                          icon: Icons.notifications_active_outlined,
                          label: 'Panggil Pelayan',
                          onTap: _openWaiterCallDialog,
                        ),
                      if (_store['enable_wifi_info'] == true &&
                          (_store['wifi_ssid']?.toString() ?? '')
                              .trim()
                              .isNotEmpty)
                        _buildActionPill(
                          context,
                          icon: Icons.wifi_rounded,
                          label: 'Info Wi-Fi',
                          onTap: _openWifiDialog,
                        ),
                      if (_store['enable_jukebox_queue'] != false)
                        _buildActionPill(
                          context,
                          icon: Icons.queue_music_rounded,
                          label: 'Jukebox & Voting',
                          onTap: _openJukeboxQueueSheet,
                        ),
                      if (hasGps)
                        _buildActionPill(
                          context,
                          icon: Icons.map_rounded,
                          label: 'Lihat Peta (Maps)',
                          onTap: _openStoreMapDialog,
                        ),
                      if (isCoffeeshop)
                        _buildActionPill(
                          context,
                          icon: Icons.table_restaurant_rounded,
                          label: 'Booking Meja',
                          onTap: () => showStoreDetailSheet(context, _store),
                        ),
                      _buildActionPill(
                        context,
                        icon: Icons.shopping_bag_outlined,
                        label: 'Order via Web',
                        onTap: () {
                          unawaited(
                            SharePlus.instance.share(
                              ShareParams(uri: Uri.parse(publicUrl)),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            if (isKaraokeMenuSupportedStore(storeType)) ...[
              _buildStoreKaraokeCard(
                context,
                surfaceColor: elevatedColor,
                textColor: textColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 20),
            ],

            // Catalog Section Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    'Menu & Produk',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: cardColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${filtered.length} item',
                    style: TextStyle(
                      color: subtextColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Search & Category Filter
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: _tonalInputDecoration(
                context,
                hintText: 'Cari produk di $name...',
                prefixIcon: Icon(Icons.search_rounded, color: subtextColor),
                fillColor: elevatedColor,
              ),
            ),
            if (_categories.length > 1) ...[
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cat in _categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(
                            cat,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: _selectedCategory == cat
                                  ? AppColors.onAccent
                                  : textColor,
                            ),
                          ),
                          selected: _selectedCategory == cat,
                          selectedColor: AppColors.spotifyGreen,
                          checkmarkColor: AppColors.onAccent,
                          backgroundColor: elevatedColor,
                          side: BorderSide.none,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 16),

            if (_loadingDetail && _allProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(24),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: elevatedColor,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Center(
                  child: Text(
                    'Belum ada produk yang cocok.',
                    style: TextStyle(color: subtextColor, fontSize: 14),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (_, box) {
                  final w = box.maxWidth;
                  final cols = w >= 960 ? 3 : (w >= 340 ? 2 : 1);
                  const spacing = 12.0;
                  final rows = <List<Map<String, dynamic>>>[];
                  for (var i = 0; i < filtered.length; i += cols) {
                    rows.add(
                      filtered.sublist(
                        i,
                        math.min(i + cols, filtered.length),
                      ),
                    );
                  }
                  return Column(
                    children: [
                      for (var r = 0; r < rows.length; r++) ...[
                        if (r > 0) const SizedBox(height: spacing),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (var c = 0; c < cols; c++) ...[
                                if (c > 0) const SizedBox(width: spacing),
                                Expanded(
                                  child: c < rows[r].length
                                      ? _buildProductCard(
                                          context,
                                          rows[r][c],
                                          slug: slug,
                                          storeType: storeType,
                                          isCoffeeshop: isCoffeeshop,
                                          elevatedColor: elevatedColor,
                                          cardColor: cardColor,
                                          textColor: textColor,
                                          subtextColor: subtextColor,
                                          mutedColor: mutedColor,
                                          subtleBorder: subtleBorder,
                                        )
                                      : const SizedBox.shrink(),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ],
                  );
                },
              ),
            const SizedBox(height: 16),
            const PlacementAdBanner(
              placement: 'storefront',
              padding: EdgeInsets.zero,
            ),
          ],
        ),
      ),
      bottomNavigationBar: _cart.isEmpty
          ? null
          : SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  color: elevatedColor,
                  border: Border(
                    top: BorderSide(color: subtleBorder),
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Keranjang ($_cartCount item)',
                            style: TextStyle(
                              color: subtextColor,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Rp ${_cartSubtotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: AppColors.spotifyGreen,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.spotifyGreen,
                        foregroundColor: AppColors.onAccent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                      onPressed: _openCheckoutSheet,
                      icon: const Icon(
                        Icons.shopping_cart_checkout_rounded,
                        size: 18,
                      ),
                      label: const Text(
                        'Checkout',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _BuyerStoreChatSheet extends StatefulWidget {
  const _BuyerStoreChatSheet({
    required this.slug,
    required this.storeName,
    this.prefillMessage,
  });

  final String slug;
  final String storeName;
  final String? prefillMessage;

  @override
  State<_BuyerStoreChatSheet> createState() => _BuyerStoreChatSheetState();
}

class _BuyerStoreChatSheetState extends State<_BuyerStoreChatSheet> {
  final _api = BackendApiService.instance;
  final _msgCtrl = TextEditingController();
  List<Map<String, dynamic>> _messages = const [];
  bool _loading = true;
  bool _sending = false;
  Timer? _pollTimer;

  @override
  void initState() {
    super.initState();
    if (widget.prefillMessage != null && widget.prefillMessage!.isNotEmpty) {
      _msgCtrl.text = widget.prefillMessage!;
    }
    unawaited(_load());
    _pollTimer = Timer.periodic(
      const Duration(seconds: 8),
      (_) => unawaited(_load(silent: true)),
    );
  }

  @override
  void dispose() {
    _pollTimer?.cancel();
    _msgCtrl.dispose();
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent && mounted) setState(() => _loading = true);
    final list = await _api.fetchBuyerStoreChat(widget.slug);
    if (!mounted) return;
    setState(() {
      _messages = list;
      _loading = false;
    });
  }

  Future<void> _send() async {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sending) return;
    setState(() => _sending = true);
    final err = await _api.sendBuyerStoreChat(widget.slug, text);
    if (!mounted) return;
    setState(() => _sending = false);
    if (err == null) {
      _msgCtrl.clear();
      await _load(silent: true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);
    final mutedColor = AppColors.muted(context);
    final cardColor = AppColors.card(context);
    final elevatedColor = AppColors.elevated(context);
    final subtleBorder = AppColors.border(context);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.highlight(context),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
            child: Row(
              children: [
                const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.spotifyGreen,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Chat • ${widget.storeName}',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: subtextColor),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: subtleBorder),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          'Mulai percakapan dengan pemilik ${widget.storeName}.',
                          style: TextStyle(color: subtextColor, fontSize: 14),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _messages.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (_, i) {
                          final m = _messages[i];
                          final isBuyer = m['sender_type'] == 'buyer';
                          return Align(
                            alignment: isBuyer
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              constraints: const BoxConstraints(maxWidth: 300),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: isBuyer
                                    ? AppColors.spotifyGreen
                                        .withValues(alpha: 0.14)
                                    : cardColor,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isBuyer ? 'Anda' : widget.storeName,
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: isBuyer
                                          ? AppColors.spotifyGreen
                                          : AppColors.infoColor(context),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    m['body']?.toString() ?? '',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
          ),
          Container(
            padding: EdgeInsets.fromLTRB(
              16,
              12,
              16,
              MediaQuery.of(context).viewInsets.bottom + 16,
            ),
            decoration: BoxDecoration(
              color: elevatedColor,
              border: Border(top: BorderSide(color: subtleBorder)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    style: TextStyle(color: textColor, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: 'Tulis pesan ke pemilik toko...',
                      hintStyle: TextStyle(color: mutedColor, fontSize: 14),
                      isDense: true,
                      filled: true,
                      fillColor: cardColor,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide.none,
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: const BorderSide(
                          color: AppColors.spotifyGreen,
                          width: 1.5,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.spotifyGreen,
                    foregroundColor: AppColors.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                  ),
                  onPressed: _sending ? null : _send,
                  child: _sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppColors.onAccent,
                          ),
                        )
                      : const Icon(Icons.send_rounded),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Widget _buildSheetHandle(BuildContext context) {
  return Center(
    child: Container(
      width: 36,
      height: 4,
      decoration: BoxDecoration(
        color: AppColors.highlight(context),
        borderRadius: BorderRadius.circular(10),
      ),
    ),
  );
}

InputDecoration _tonalInputDecoration(
  BuildContext context, {
  String? labelText,
  String? hintText,
  Widget? prefixIcon,
  Color? fillColor,
}) {
  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    prefixIcon: prefixIcon,
    isDense: true,
    filled: true,
    fillColor: fillColor ?? AppColors.card(context),
    labelStyle: TextStyle(color: AppColors.subtext(context), fontSize: 12),
    hintStyle: TextStyle(color: AppColors.muted(context), fontSize: 14),
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(14),
      borderSide: const BorderSide(color: AppColors.spotifyGreen, width: 1.5),
    ),
  );
}

class _StoreCheckoutSheet extends StatefulWidget {
  const _StoreCheckoutSheet({
    required this.slug,
    required this.cart,
    required this.cartCount,
    required this.cartSubtotal,
    required this.enableModifiers,
    required this.modifierOptions,
  });

  final String slug;
  final Map<int, int> cart;
  final int cartCount;
  final double cartSubtotal;
  final bool enableModifiers;
  final List<String> modifierOptions;

  @override
  State<_StoreCheckoutSheet> createState() => _StoreCheckoutSheetState();
}

class _StoreCheckoutSheetState extends State<_StoreCheckoutSheet> {
  final _api = BackendApiService.instance;
  final _tableCtrl = TextEditingController();
  final _voucherCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  final Set<String> _selectedModifiers = {};
  bool _submitting = false;

  @override
  void dispose() {
    _tableCtrl.dispose();
    _voucherCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitOrder() async {
    setState(() => _submitting = true);
    final items = widget.cart.entries
        .map((e) => {
              'product_id': e.key,
              'qty': e.value,
            })
        .toList();
    final combinedNotes = [
      if (_selectedModifiers.isNotEmpty) _selectedModifiers.join(', '),
      if (_notesCtrl.text.trim().isNotEmpty) _notesCtrl.text.trim(),
    ].join(' • ');
    final res = await _api.placeBuyerStoreOrder(
      widget.slug,
      items: items,
      tableNumber: _tableCtrl.text,
      voucherCode: _voucherCtrl.text,
      notes: combinedNotes,
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    if (res.error != null || res.order == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.error ?? 'Gagal mengirim pesanan.',
          ),
        ),
      );
      return;
    }
    Navigator.pop(context, res.order);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildSheetHandle(context),
          const SizedBox(height: 16),
          Text(
            'Checkout Pesanan (${widget.cartCount} item)',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Subtotal: Rp ${widget.cartSubtotal.toStringAsFixed(0)}',
            style: const TextStyle(
              color: AppColors.spotifyGreen,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _tableCtrl,
            decoration: _tonalInputDecoration(
              context,
              labelText: 'Nomor Meja (Opsional)',
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _voucherCtrl,
            textCapitalization: TextCapitalization.characters,
            decoration: _tonalInputDecoration(
              context,
              labelText: 'Kode Voucher (Opsional)',
            ),
          ),
          const SizedBox(height: 12),
          if (widget.enableModifiers && widget.modifierOptions.isNotEmpty) ...[
            Text(
              'Kustomisasi Menu (Opsional)',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.subtext(context),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mod in widget.modifierOptions)
                  FilterChip(
                    label: Text(
                      mod,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: _selectedModifiers.contains(mod)
                            ? AppColors.onAccent
                            : AppColors.text(context),
                      ),
                    ),
                    selected: _selectedModifiers.contains(mod),
                    selectedColor: AppColors.spotifyGreen,
                    checkmarkColor: AppColors.onAccent,
                    backgroundColor: AppColors.card(context),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    onSelected: (sel) => setState(() {
                      if (sel) {
                        _selectedModifiers.add(mod);
                      } else {
                        _selectedModifiers.remove(mod);
                      }
                    }),
                  ),
              ],
            ),
            const SizedBox(height: 12),
          ],
          TextField(
            controller: _notesCtrl,
            decoration: _tonalInputDecoration(
              context,
              labelText: 'Catatan untuk Kasir (Opsional)',
            ),
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.spotifyGreen,
              foregroundColor: AppColors.onAccent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: _submitting ? null : _submitOrder,
            icon: const Icon(Icons.shopping_bag_rounded),
            label: Text(
              _submitting ? 'Mengirim...' : 'Kirim Pesanan ke Kasir',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WaiterCallDialog extends StatefulWidget {
  const _WaiterCallDialog({required this.slug});

  final String slug;

  @override
  State<_WaiterCallDialog> createState() => _WaiterCallDialogState();
}

class _WaiterCallDialogState extends State<_WaiterCallDialog> {
  final _api = BackendApiService.instance;
  final _tableCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();
  String _callType = 'waiter';
  bool _sending = false;

  @override
  void dispose() {
    _tableCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _submitCall() async {
    if (_tableCtrl.text.trim().isEmpty) return;
    setState(() => _sending = true);
    final err = await _api.callStoreWaiter(
      widget.slug,
      tableNumber: _tableCtrl.text,
      callType: _callType,
      notes: _notesCtrl.text,
    );
    if (!mounted) return;
    setState(() => _sending = false);
    Navigator.pop(context, (error: err));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      backgroundColor: AppColors.elevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'Panggil Pelayan / Minta Bill',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.text(context),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _tableCtrl,
              decoration: _tonalInputDecoration(
                context,
                labelText: 'Nomor Meja (wajib)',
                hintText: 'Contoh: A2',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _callType,
              isExpanded: true,
              dropdownColor: AppColors.elevated(context),
              decoration: _tonalInputDecoration(context, labelText: 'Keperluan'),
              items: const [
                DropdownMenuItem(
                  value: 'waiter',
                  child: Text(
                    'Panggil Pelayan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: 'bill',
                  child: Text(
                    'Minta Bill / Bayar',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: 'ice',
                  child: Text(
                    'Minta Tambahan Es / Air',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                DropdownMenuItem(
                  value: 'cutlery',
                  child: Text(
                    'Minta Sedotan / Alat Makan',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              onChanged: (v) => setState(() => _callType = v ?? 'waiter'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _notesCtrl,
              decoration: _tonalInputDecoration(
                context,
                labelText: 'Catatan (Opsional)',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.spotifyGreen,
            foregroundColor: AppColors.onAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          onPressed: _sending ? null : _submitCall,
          child: Text(_sending ? 'Mengirim...' : 'Kirim Panggilan'),
        ),
      ],
    );
  }
}

class _OrderTrackerDialog extends StatefulWidget {
  const _OrderTrackerDialog({
    required this.slug,
    this.initialCode,
  });

  final String slug;
  final String? initialCode;

  @override
  State<_OrderTrackerDialog> createState() => _OrderTrackerDialogState();
}

class _OrderTrackerDialogState extends State<_OrderTrackerDialog> {
  final _api = BackendApiService.instance;
  late final TextEditingController _codeCtrl;
  Map<String, dynamic>? _trackedOrder;
  String? _errMsg;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _codeCtrl = TextEditingController(text: widget.initialCode ?? '');
  }

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  Future<void> _trackOrder() async {
    if (_codeCtrl.text.trim().isEmpty) return;
    setState(() {
      _loading = true;
      _errMsg = null;
    });
    final res = await _api.trackStoreOrder(
      widget.slug,
      _codeCtrl.text,
    );
    if (!mounted) return;
    setState(() {
      _loading = false;
      _trackedOrder = res.order;
      _errMsg = res.error;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      backgroundColor: AppColors.elevated(context),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      title: Text(
        'Lacak Status Pesanan',
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
          color: AppColors.text(context),
        ),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _codeCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: _tonalInputDecoration(
                      context,
                      labelText: 'Kode Pesanan (ORD-...)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.spotifyGreen,
                    foregroundColor: AppColors.onAccent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: _loading ? null : _trackOrder,
                  child: Text(_loading ? '...' : 'Cek'),
                ),
              ],
            ),
            if (_errMsg != null) ...[
              const SizedBox(height: 12),
              Text(
                _errMsg!,
                style: TextStyle(
                  color: AppColors.errorColor(context),
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
            if (_trackedOrder != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Kode: ${_trackedOrder!['order_code']}',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Status: ${(_trackedOrder!['status'] ?? '').toString().toUpperCase()}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext(context),
                      ),
                    ),
                    Text(
                      'Total: Rp ${_trackedOrder!['total_amount']}',
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.subtext(context),
                      ),
                    ),
                    if (_trackedOrder!['table_number'] != null)
                      Text(
                        'Meja: ${_trackedOrder!['table_number']}',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.subtext(context),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Tutup'),
        ),
      ],
    );
  }
}

class _JukeboxQueueSheet extends StatefulWidget {
  const _JukeboxQueueSheet({
    required this.slug,
    required this.initialQueue,
    required this.onRefreshQueue,
  });

  final String slug;
  final List<Map<String, dynamic>> initialQueue;
  final Future<List<Map<String, dynamic>>?> Function() onRefreshQueue;

  @override
  State<_JukeboxQueueSheet> createState() => _JukeboxQueueSheetState();
}

class _JukeboxQueueSheetState extends State<_JukeboxQueueSheet> {
  final _api = BackendApiService.instance;
  final _songCtrl = TextEditingController();
  final _artistCtrl = TextEditingController();
  final _tableCtrl = TextEditingController();
  late List<Map<String, dynamic>> _queue;

  @override
  void initState() {
    super.initState();
    _queue = widget.initialQueue
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  void dispose() {
    _songCtrl.dispose();
    _artistCtrl.dispose();
    _tableCtrl.dispose();
    super.dispose();
  }

  Future<void> _requestSong() async {
    if (_songCtrl.text.trim().length < 2) return;
    final err = await _api.requestPublicJukebox(
      widget.slug,
      songTitle: _songCtrl.text,
      artistName: _artistCtrl.text,
      tableNumber: _tableCtrl.text,
    );
    if (!mounted) return;
    if (err == null) {
      _songCtrl.clear();
      _artistCtrl.clear();
      final refreshed = await widget.onRefreshQueue();
      if (!mounted || refreshed == null) return;
      setState(() => _queue = refreshed);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        20,
        12,
        20,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSheetHandle(context),
            const SizedBox(height: 16),
            Text(
              'Antrean Lagu Jukebox & Voting',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 12),
            if (_queue.isEmpty)
              Text(
                'Belum ada lagu di antrean. Jadilah yang pertama request!',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.subtext(context),
                ),
              )
            else
              for (final q in _queue)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${q['song_title']} ${q['artist_name'] != null ? '- ${q['artist_name']}' : ''}',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Oleh ${q['requester_name'] ?? 'Pengunjung'} • ${q['status']}',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColors.subtext(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        TextButton.icon(
                          style: TextButton.styleFrom(
                            backgroundColor: AppColors.elevated(context),
                            foregroundColor: AppColors.spotifyGreen,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          onPressed: () async {
                            final id = (q['id'] as num?)?.toInt() ?? 0;
                            if (id <= 0) return;
                            final nextVotes =
                                await _api.voteJukeboxRequest(widget.slug, id);
                            if (!mounted || nextVotes == null) return;
                            setState(() => q['votes_count'] = nextVotes);
                          },
                          icon: const Icon(
                            Icons.thumb_up_alt_outlined,
                            size: 15,
                          ),
                          label: Text(
                            '${q['votes_count'] ?? 1}',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            Divider(height: 24, color: AppColors.border(context)),
            TextField(
              controller: _songCtrl,
              decoration: _tonalInputDecoration(
                context,
                labelText: 'Judul Lagu Request',
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _artistCtrl,
                    decoration: _tonalInputDecoration(
                      context,
                      labelText: 'Artis (Opsional)',
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _tableCtrl,
                    decoration: _tonalInputDecoration(
                      context,
                      labelText: 'No. Meja',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.spotifyGreen,
                foregroundColor: AppColors.onAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _requestSong,
              icon: const Icon(Icons.music_note_rounded),
              label: const Text(
                'Kirim Request Lagu',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreKaraokeSheet extends StatefulWidget {
  const _StoreKaraokeSheet({
    required this.storeName,
    required this.title,
    required this.artist,
  });

  final String storeName;
  final String title;
  final String artist;

  @override
  State<_StoreKaraokeSheet> createState() => _StoreKaraokeSheetState();
}

class _StoreKaraokeSheetState extends State<_StoreKaraokeSheet> {
  final ScrollController _scrollCtrl = ScrollController();
  List<LyricLine> _lines = const [];
  bool _loading = true;
  bool _playing = true;
  Duration _elapsed = Duration.zero;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _loadLyrics();
    _ticker = Timer.periodic(const Duration(milliseconds: 250), (_) {
      if (!mounted || !_playing || _lines.isEmpty) return;
      setState(() {
        _elapsed += const Duration(milliseconds: 250);
      });
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadLyrics() async {
    setState(() => _loading = true);
    final track = TrackItem(
      id: 'store_karaoke_${widget.title}_${widget.artist}',
      title: widget.title,
      artist: widget.artist,
      album: widget.storeName,
      sourceType: TrackSourceType.remoteStream,
      pathOrUrl: '',
      directoryPath: '',
      directoryName: widget.storeName,
    );
    var lines = await LyricsService.loadLyricsForTrack(track);
    if (lines.isEmpty) {
      lines = await LyricsService.fetchAndCacheOnlineLyrics(track);
    }
    if (!mounted) return;
    setState(() {
      _lines = lines;
      _loading = false;
    });
  }

  void _shiftElapsed(Duration delta) {
    final next = _elapsed + delta;
    setState(() {
      _elapsed = next.isNegative ? Duration.zero : next;
    });
  }

  String _fmtDuration(Duration d) {
    final m = d.inMinutes.toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final bgColor = AppColors.elevated(context);
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);
    final subtleBorder = AppColors.border(context);
    final activeIdx = LyricsService.activeLineIndex(_lines, _elapsed);

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          const SizedBox(height: 12),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.highlight(context),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 8, 8),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.spotifyGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.mic_rounded,
                    color: AppColors.spotifyGreen,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        '${widget.artist.isNotEmpty ? widget.artist : widget.storeName} • Karaoke Toko',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(color: subtextColor, fontSize: 12),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Tutup',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: subtextColor),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: subtleBorder),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _lines.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.lyrics_outlined,
                                size: 44,
                                color: subtextColor,
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Lirik untuk lagu ini belum tersedia.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.tonalIcon(
                                onPressed: _loadLyrics,
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Muat Ulang Lirik'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: _scrollCtrl,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        itemCount: _lines.length,
                        itemBuilder: (context, idx) {
                          final line = _lines[idx];
                          final isActive = idx == activeIdx;
                          return InkWell(
                            onTap: () => setState(() => _elapsed = line.timestamp),
                            borderRadius: BorderRadius.circular(10),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 12,
                              ),
                              child: Text(
                                line.text,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isActive ? 16 : 14,
                                  fontWeight: isActive
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                  color: isActive
                                      ? AppColors.spotifyGreen
                                      : subtextColor,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
          ),
          if (_lines.isNotEmpty)
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: subtleBorder),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _fmtDuration(_elapsed),
                      maxLines: 1,
                      style: TextStyle(
                        color: subtextColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            TextButton(
                              onPressed: () =>
                                  _shiftElapsed(const Duration(seconds: -1)),
                              child: const Text('-1s'),
                            ),
                            IconButton(
                              tooltip:
                                  _playing ? 'Jeda Lirik' : 'Lanjutkan Lirik',
                              onPressed: () =>
                                  setState(() => _playing = !_playing),
                              icon: Icon(
                                _playing
                                    ? Icons.pause_circle_filled_rounded
                                    : Icons.play_circle_filled_rounded,
                                size: 36,
                                color: AppColors.spotifyGreen,
                              ),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _shiftElapsed(const Duration(seconds: 1)),
                              child: const Text('+1s'),
                            ),
                            IconButton(
                              tooltip: 'Ulang dari Awal',
                              onPressed: () =>
                                  setState(() => _elapsed = Duration.zero),
                              icon: Icon(
                                Icons.replay_rounded,
                                size: 20,
                                color: subtextColor,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
