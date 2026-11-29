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

    final tableCtrl = TextEditingController();
    final voucherCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    final selectedModifiers = <String>{};
    final enableModifiers = _store['enable_menu_modifiers'] != false;
    final modifierOptions = (_store['menu_modifiers'] as List<dynamic>? ??
            const ['Hot', 'Ice', 'Less Sugar', 'Normal Sugar', 'Extra Shot'])
        .map((e) => e.toString().trim())
        .where((e) => e.isNotEmpty)
        .toList();
    var submitting = false;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                18,
                16,
                18,
                MediaQuery.of(ctx).viewInsets.bottom + 20,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Checkout Pesanan ($_cartCount item)',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text(ctx),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Subtotal: Rp ${_cartSubtotal.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: Color(0xFF22C55E),
                      fontWeight: FontWeight.w800,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: tableCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Meja (Opsional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: voucherCtrl,
                    textCapitalization: TextCapitalization.characters,
                    decoration: const InputDecoration(
                      labelText: 'Kode Voucher (Opsional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (enableModifiers && modifierOptions.isNotEmpty) ...[
                    Text(
                      'Kustomisasi Menu (Opsional):',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.subtext(ctx),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final mod in modifierOptions)
                          FilterChip(
                            label: Text(mod, style: const TextStyle(fontSize: 11.5)),
                            selected: selectedModifiers.contains(mod),
                            onSelected: (sel) => setModalState(() {
                              if (sel) {
                                selectedModifiers.add(mod);
                              } else {
                                selectedModifiers.remove(mod);
                              }
                            }),
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),
                  ],
                  TextField(
                    controller: notesCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Catatan untuk Kasir (Opsional)',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.spotifyGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: submitting
                        ? null
                        : () async {
                            setModalState(() => submitting = true);
                            final items = _cart.entries
                                .map((e) => {
                                      'product_id': e.key,
                                      'qty': e.value,
                                    })
                                .toList();
                            final combinedNotes = [
                              if (selectedModifiers.isNotEmpty)
                                selectedModifiers.join(', '),
                              if (notesCtrl.text.trim().isNotEmpty)
                                notesCtrl.text.trim(),
                            ].join(' • ');
                            final res = await _api.placeBuyerStoreOrder(
                              slug,
                              items: items,
                              tableNumber: tableCtrl.text,
                              voucherCode: voucherCtrl.text,
                              notes: combinedNotes,
                            );
                            if (!ctx.mounted) return;
                            setModalState(() => submitting = false);
                            if (res.error != null || res.order == null) {
                              ScaffoldMessenger.of(ctx).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    res.error ?? 'Gagal mengirim pesanan.',
                                  ),
                                ),
                              );
                              return;
                            }
                            Navigator.pop(ctx);
                            if (!mounted) return;
                            final ord = res.order!;
                            setState(() {
                              _cart.clear();
                              _lastOrderCode = ord['order_code']?.toString();
                            });
                            await showDialog<void>(
                              context: context,
                              builder: (dCtx) => AlertDialog(
                                title: const Text('Pesanan Masuk Antrean POS!'),
                                content: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Kode Order: ${ord['order_code'] ?? '-'}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Total Bayar: Rp ${ord['total_amount'] ?? 0}',
                                    ),
                                    if (ord['qris_image_url'] != null &&
                                        ord['qris_image_url']
                                            .toString()
                                            .isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      const Text('Scan QRIS Toko untuk bayar:'),
                                      const SizedBox(height: 6),
                                      Center(
                                        child: Image.network(
                                          ord['qris_image_url'].toString(),
                                          height: 180,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(dCtx),
                                    child: const Text('Tutup'),
                                  ),
                                ],
                              ),
                            );
                          },
                    icon: const Icon(Icons.shopping_bag_rounded),
                    label: Text(
                      submitting ? 'Mengirim...' : 'Kirim Pesanan ke Kasir',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
    tableCtrl.dispose();
    voucherCtrl.dispose();
    notesCtrl.dispose();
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
      builder: (ctx) => AlertDialog(
        title: const Text('Wi-Fi Pengunjung'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              child: QrImageView(
                data: qrPayload,
                size: 180,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text('Nama Wi-Fi (SSID): $ssid',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            if (pass.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text('Password: $pass'),
            ],
          ],
        ),
        actions: [
          if (pass.isNotEmpty)
            TextButton(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: pass));
                if (!ctx.mounted) return;
                ScaffoldMessenger.of(ctx).showSnackBar(
                  const SnackBar(content: Text('Password Wi-Fi disalin.')),
                );
              },
              child: const Text('Salin Password'),
            ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _openWaiterCallDialog() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;
    final tableCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    var callType = 'waiter';
    var sending = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Panggil Pelayan / Minta Bill'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: tableCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nomor Meja (wajib)',
                  hintText: 'Contoh: A2',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: callType,
                decoration: const InputDecoration(
                  labelText: 'Keperluan',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
                items: const [
                  DropdownMenuItem(value: 'waiter', child: Text('Panggil Pelayan')),
                  DropdownMenuItem(value: 'bill', child: Text('Minta Bill / Bayar')),
                  DropdownMenuItem(value: 'ice', child: Text('Minta Tambahan Es / Air')),
                  DropdownMenuItem(value: 'cutlery', child: Text('Minta Sedotan / Alat Makan')),
                ],
                onChanged: (v) => setDState(() => callType = v ?? 'waiter'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: notesCtrl,
                decoration: const InputDecoration(
                  labelText: 'Catatan (Opsional)',
                  border: OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: sending
                  ? null
                  : () async {
                      if (tableCtrl.text.trim().isEmpty) return;
                      setDState(() => sending = true);
                      final err = await _api.callStoreWaiter(
                        slug,
                        tableNumber: tableCtrl.text,
                        callType: callType,
                        notes: notesCtrl.text,
                      );
                      if (!ctx.mounted) return;
                      setDState(() => sending = false);
                      Navigator.pop(ctx);
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            err ?? 'Panggilan meja dikirim ke kasir/pelayan!',
                          ),
                        ),
                      );
                    },
              child: Text(sending ? 'Mengirim...' : 'Kirim Panggilan'),
            ),
          ],
        ),
      ),
    );
    tableCtrl.dispose();
    notesCtrl.dispose();
  }

  Future<void> _openOrderTrackerDialog() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;
    final codeCtrl = TextEditingController(text: _lastOrderCode ?? '');
    Map<String, dynamic>? trackedOrder;
    String? errMsg;
    var loading = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDState) => AlertDialog(
          title: const Text('Lacak Status Pesanan'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: codeCtrl,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'Kode Pesanan (ORD-...)',
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: loading
                        ? null
                        : () async {
                            if (codeCtrl.text.trim().isEmpty) return;
                            setDState(() {
                              loading = true;
                              errMsg = null;
                            });
                            final res = await _api.trackStoreOrder(
                              slug,
                              codeCtrl.text,
                            );
                            if (!ctx.mounted) return;
                            setDState(() {
                              loading = false;
                              trackedOrder = res.order;
                              errMsg = res.error;
                            });
                          },
                    child: Text(loading ? '...' : 'Cek'),
                  ),
                ],
              ),
              if (errMsg != null) ...[
                const SizedBox(height: 10),
                Text(errMsg!, style: const TextStyle(color: Colors.redAccent)),
              ],
              if (trackedOrder != null) ...[
                const SizedBox(height: 12),
                Text(
                  'Kode: ${trackedOrder!['order_code']}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                Text('Status: ${(trackedOrder!['status'] ?? '').toString().toUpperCase()}'),
                Text('Total: Rp ${trackedOrder!['total_amount']}'),
                if (trackedOrder!['table_number'] != null)
                  Text('Meja: ${trackedOrder!['table_number']}'),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Tutup'),
            ),
          ],
        ),
      ),
    );
    codeCtrl.dispose();
  }

  Future<void> _openJukeboxQueueSheet() async {
    final slug = _store['slug']?.toString() ?? '';
    if (slug.isEmpty) return;
    final songCtrl = TextEditingController();
    final artistCtrl = TextEditingController();
    final tableCtrl = TextEditingController();
    var queue = (_store['jukebox_queue'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setMState) => Padding(
          padding: EdgeInsets.fromLTRB(
            18,
            16,
            18,
            MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Antrean Lagu Jukebox & Voting',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 10),
                if (queue.isEmpty)
                  const Text('Belum ada lagu di antrean. Jadilah yang pertama request!')
                else
                  for (final q in queue)
                    ListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: Text(
                        '${q['song_title']} ${q['artist_name'] != null ? '- ${q['artist_name']}' : ''}',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      subtitle: Text('Oleh ${q['requester_name'] ?? 'Pengunjung'} • ${q['status']}'),
                      trailing: OutlinedButton.icon(
                        onPressed: () async {
                          final id = (q['id'] as num?)?.toInt() ?? 0;
                          if (id <= 0) return;
                          final nextVotes = await _api.voteJukeboxRequest(slug, id);
                          if (!ctx.mounted || nextVotes == null) return;
                          setMState(() => q['votes_count'] = nextVotes);
                        },
                        icon: const Icon(Icons.thumb_up_alt_outlined, size: 15),
                        label: Text('${q['votes_count'] ?? 1}'),
                      ),
                    ),
                const Divider(height: 20),
                TextField(
                  controller: songCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Judul Lagu Request',
                    border: OutlineInputBorder(),
                    isDense: true,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: artistCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Artis (Opsional)',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: tableCtrl,
                        decoration: const InputDecoration(
                          labelText: 'No. Meja',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                FilledButton.icon(
                  onPressed: () async {
                    if (songCtrl.text.trim().length < 2) return;
                    final err = await _api.requestPublicJukebox(
                      slug,
                      songTitle: songCtrl.text,
                      artistName: artistCtrl.text,
                      tableNumber: tableCtrl.text,
                    );
                    if (!ctx.mounted) return;
                    if (err == null) {
                      songCtrl.clear();
                      artistCtrl.clear();
                      await _loadFullStore();
                      if (!ctx.mounted) return;
                      setMState(() {
                        queue = (_store['jukebox_queue'] as List<dynamic>? ?? const [])
                            .whereType<Map<String, dynamic>>()
                            .map((e) => Map<String, dynamic>.from(e))
                            .toList();
                      });
                    } else {
                      ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(content: Text(err)));
                    }
                  },
                  icon: const Icon(Icons.music_note_rounded),
                  label: const Text('Kirim Request Lagu'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    songCtrl.dispose();
    artistCtrl.dispose();
    tableCtrl.dispose();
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

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.location_on_rounded, color: Color(0xFFE50914)),
            const SizedBox(width: 8),
            Expanded(child: Text('Lokasi ${_store['name'] ?? 'Toko'}')),
          ],
        ),
        content: SizedBox(
          width: 480,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (addr.isNotEmpty) ...[
                Text(addr, style: const TextStyle(fontSize: 13)),
                const SizedBox(height: 10),
              ],
              SizedBox(
                height: 240,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: LayoutBuilder(
                    builder: (_, box) {
                      const tileSize = 256.0;
                      final ox = box.maxWidth / 2 - fx * tileSize;
                      final oy = box.maxHeight / 2 - fy * tileSize;
                      return Stack(
                        children: [
                          Container(color: const Color(0xFF1E293B)),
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
                                    color: const Color(0xFF334155),
                                  ),
                                ),
                              ),
                          const Center(
                            child: Padding(
                              padding: EdgeInsets.only(bottom: 32),
                              child: Icon(
                                Icons.location_on_rounded,
                                color: Color(0xFFE50914),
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
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Tutup'),
          ),
          FilledButton.icon(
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
    );
  }

  Widget _buildStoreKaraokeCard(
    BuildContext context, {
    required Color cardColor,
    required Color borderColor,
    required Color subtextColor,
  }) {
    final title = _store['now_playing_title']?.toString().trim() ?? '';
    final artist = _store['now_playing_artist']?.toString().trim() ?? '';
    final hasSong = title.isNotEmpty;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: const Color(0xFF0284C7).withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.mic_rounded,
              color: Color(0xFF38BDF8),
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Karaoke Lagu Toko',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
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
          ),
          IconButton(
            tooltip: 'Refresh Lagu Toko',
            onPressed: _loadFullStore,
            icon: const Icon(Icons.refresh_rounded, size: 20),
          ),
          const SizedBox(width: 4),
          FilledButton.icon(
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
            icon: const Icon(Icons.lyrics_rounded, size: 17),
            label: const Text('Karaoke'),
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
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
    final cardColor = AppColors.card(context);
    final borderColor = AppColors.highlight(context);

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
        title: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: 'Chat Pemilik Toko',
            icon: const Icon(Icons.chat_rounded, color: Color(0xFF0284C7)),
            onPressed: () => _openBuyerChat(),
          ),
          IconButton(
            tooltip: 'Bagikan Link Toko',
            icon: const Icon(Icons.share_rounded),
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
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Shopee-style Store Header Card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: AppColors.spotifyGreen.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.storefront_rounded,
                          color: AppColors.spotifyGreen,
                          size: 32,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    name,
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 3,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (_store['is_open'] == false
                                            ? Colors.redAccent
                                            : const Color(0xFF22C55E))
                                        .withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(999),
                                  ),
                                  child: Text(
                                    _store['is_open'] == false ? 'TUTUP' : 'BUKA',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w800,
                                      color: _store['is_open'] == false
                                          ? Colors.redAccent
                                          : const Color(0xFF22C55E),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 10,
                              children: [
                                Text(
                                  storeType.toUpperCase(),
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                if ((_store['rating_count'] as num? ?? 0) > 0)
                                  Text(
                                    '★ ${_store['rating_avg']} (${_store['rating_count']})',
                                    style: const TextStyle(
                                      color: Color(0xFFF59E0B),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                Text(
                                  '${_allProducts.length} Produk',
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 12,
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
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(color: subtextColor, fontSize: 12.5),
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
                          size: 15,
                          color: subtextColor,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'Jam buka: $hours',
                          style: TextStyle(color: subtextColor, fontSize: 12),
                        ),
                      ],
                    ),
                  ],
                  if (_store['enable_table_status'] != false) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (((_store['available_tables_count'] as num?)?.toInt() ?? 0) > 0)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: const Icon(Icons.table_bar_rounded, size: 15, color: Color(0xFF22C55E)),
                            label: Text(
                              'Sisa ${_store['available_tables_count']} Meja Kosong',
                              style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w700),
                            ),
                          ),
                        if (_store['has_power_outlets'] == true)
                          const Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: Icon(Icons.power_rounded, size: 15, color: Color(0xFF0EA5E9)),
                            label: Text('Colokan Tersedia', style: TextStyle(fontSize: 11.5)),
                          ),
                        if (_store['has_smoking_area'] == true)
                          const Chip(
                            visualDensity: VisualDensity.compact,
                            avatar: Icon(Icons.smoking_rooms_rounded, size: 15, color: Colors.amber),
                            label: Text('Area Smoking', style: TextStyle(fontSize: 11.5)),
                          ),
                        if ((_store['table_status_note']?.toString() ?? '').trim().isNotEmpty)
                          Chip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              _store['table_status_note'].toString(),
                              style: const TextStyle(fontSize: 11.5),
                            ),
                          ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton.icon(
                        onPressed: () => _openBuyerChat(),
                        icon: const Icon(Icons.chat_rounded, size: 17),
                        label: Text(
                          _isLoggedIn
                              ? 'Chat Pemilik Toko'
                              : 'Login untuk Chat Toko',
                        ),
                      ),
                      if (_store['enable_order_tracking'] != false)
                        OutlinedButton.icon(
                          onPressed: _openOrderTrackerDialog,
                          icon: const Icon(Icons.local_shipping_outlined, size: 17),
                          label: const Text('Lacak Pesanan'),
                        ),
                      if (_store['enable_waiter_call'] != false)
                        OutlinedButton.icon(
                          onPressed: _openWaiterCallDialog,
                          icon: const Icon(Icons.notifications_active_outlined, size: 17),
                          label: const Text('Panggil Pelayan'),
                        ),
                      if (_store['enable_wifi_info'] == true &&
                          (_store['wifi_ssid']?.toString() ?? '').trim().isNotEmpty)
                        OutlinedButton.icon(
                          onPressed: _openWifiDialog,
                          icon: const Icon(Icons.wifi_rounded, size: 17),
                          label: const Text('Info Wi-Fi'),
                        ),
                      if (_store['enable_jukebox_queue'] != false)
                        OutlinedButton.icon(
                          onPressed: _openJukeboxQueueSheet,
                          icon: const Icon(Icons.queue_music_rounded, size: 17),
                          label: const Text('Jukebox & Voting'),
                        ),
                      if (hasGps)
                        OutlinedButton.icon(
                          onPressed: _openStoreMapDialog,
                          icon: const Icon(Icons.map_rounded, size: 17),
                          label: const Text('Lihat Peta (Maps)'),
                        ),
                      if (isCoffeeshop)
                        OutlinedButton.icon(
                          onPressed: () => showStoreDetailSheet(context, _store),
                          icon: const Icon(Icons.table_restaurant_rounded, size: 17),
                          label: const Text('Booking Meja'),
                        ),
                      OutlinedButton.icon(
                        onPressed: () {
                          unawaited(
                            SharePlus.instance.share(
                              ShareParams(uri: Uri.parse(publicUrl)),
                            ),
                          );
                        },
                        icon: const Icon(Icons.shopping_bag_outlined, size: 17),
                        label: const Text('Order via Web'),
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
                cardColor: cardColor,
                borderColor: borderColor,
                subtextColor: subtextColor,
              ),
              const SizedBox(height: 16),
            ],

            // Search & Category Filter
            TextField(
              controller: _searchCtrl,
              onChanged: (v) => setState(() => _query = v),
              decoration: InputDecoration(
                hintText: 'Cari produk di $name...',
                prefixIcon: const Icon(Icons.search_rounded),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: borderColor),
                ),
              ),
            ),
            if (_categories.length > 1) ...[
              const SizedBox(height: 10),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final cat in _categories)
                      Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(cat),
                          selected: _selectedCategory == cat,
                          onSelected: (_) =>
                              setState(() => _selectedCategory = cat),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            if (_loadingDetail && _allProducts.isEmpty)
              const Padding(
                padding: EdgeInsets.all(32),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (filtered.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: borderColor),
                ),
                child: Center(
                  child: Text(
                    'Belum ada produk yang cocok.',
                    style: TextStyle(color: subtextColor),
                  ),
                ),
              )
            else
              LayoutBuilder(
                builder: (_, box) {
                  final w = box.maxWidth;
                  final cols = w >= 1000 ? 4 : (w >= 650 ? 3 : 2);
                  const spacing = 12.0;
                  final cardW = (w - spacing * (cols - 1)) / cols;
                  return Wrap(
                    spacing: spacing,
                    runSpacing: spacing,
                    children: [
                      for (final p in filtered)
                        SizedBox(
                          width: cardW,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: borderColor),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  height: 92,
                                  width: double.infinity,
                                  decoration: BoxDecoration(
                                    color: AppColors.elevated(context),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Icon(
                                    isCoffeeshop
                                        ? Icons.coffee_rounded
                                        : Icons.inventory_2_outlined,
                                    size: 36,
                                    color: subtextColor,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  p['category']?.toString() ?? 'Umum',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: subtextColor,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 2),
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
                                const SizedBox(height: 6),
                                Text(
                                  'Rp ${p['price'] ?? 0} / ${p['unit'] ?? 'pcs'}',
                                  style: const TextStyle(
                                    color: Color(0xFF22C55E),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Builder(
                                  builder: (_) {
                                    final rawAttrs = p['attributes'];
                                    final attrs = rawAttrs is Map
                                        ? Map<String, dynamic>.from(rawAttrs)
                                        : const <String, dynamic>{};
                                    final isRental = storeType == 'rental_kendaraan';
                                    final isHomestay = storeType == 'homestay';
                                    if (!isRental && !isHomestay) {
                                      return Padding(
                                        padding: const EdgeInsets.only(top: 2),
                                        child: Text(
                                          'Stok: ${p['stock'] ?? 0}',
                                          style: TextStyle(
                                            color: subtextColor,
                                            fontSize: 11,
                                          ),
                                        ),
                                      );
                                    }
                                    final specs = <String>[
                                      if (isRental) ...[
                                        if (attrs['vehicle_type'] != null)
                                          attrs['vehicle_type'].toString(),
                                        if (attrs['transmission'] != null)
                                          attrs['transmission'].toString(),
                                        if (attrs['fuel_type'] != null)
                                          attrs['fuel_type'].toString(),
                                        if (attrs['seats'] != null)
                                          '${attrs['seats']} Kursi',
                                        if (attrs['year'] != null &&
                                            attrs['year'].toString().isNotEmpty)
                                          'Thn ${attrs['year']}',
                                        attrs['with_driver'] == true
                                            ? 'Dengan Sopir'
                                            : 'Lepas Kunci',
                                      ] else ...[
                                        if (attrs['property_type'] != null)
                                          attrs['property_type'].toString(),
                                        if (attrs['bedrooms'] != null)
                                          '${attrs['bedrooms']} KT',
                                        if (attrs['bathrooms'] != null)
                                          '${attrs['bathrooms']} KM',
                                        if (attrs['furnished'] == true)
                                          'Full Furnished',
                                        if (attrs['facilities'] != null &&
                                            attrs['facilities'].toString().isNotEmpty)
                                          attrs['facilities'].toString(),
                                      ],
                                    ];
                                    return Padding(
                                      padding: const EdgeInsets.only(top: 4),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          if (specs.isNotEmpty)
                                            Text(
                                              specs.join(' • '),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                color: subtextColor,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          const SizedBox(height: 2),
                                          Text(
                                            'Unit tersedia: ${p['stock'] ?? 0}',
                                            style: TextStyle(
                                              color: subtextColor,
                                              fontSize: 11,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 8,
                                          ),
                                        ),
                                        onPressed: () {
                                          final pid = (p['id'] as num?)?.toInt();
                                          if (slug.isNotEmpty && pid != null) {
                                            unawaited(
                                              _api.trackStoreView(
                                                slug,
                                                productId: pid,
                                              ),
                                            );
                                          }
                                          unawaited(
                                            _openBuyerChat(
                                              prefillMessage:
                                                  'Halo, apakah produk "${p['name']}" (Rp ${p['price']}) masih tersedia?',
                                            ),
                                          );
                                        },
                                        child: const Text(
                                          'Tanya',
                                          style: TextStyle(fontSize: 11.5),
                                        ),
                                      ),
                                    ),
                                    if ((p['id'] as num?) != null &&
                                        _store['is_open'] != false) ...[
                                      const SizedBox(width: 6),
                                      Builder(
                                        builder: (_) {
                                          final pid = (p['id'] as num).toInt();
                                          final qty = _cart[pid] ?? 0;
                                          if (qty <= 0) {
                                            return Expanded(
                                              child: FilledButton(
                                                style: FilledButton.styleFrom(
                                                  backgroundColor:
                                                      AppColors.spotifyGreen,
                                                  foregroundColor: Colors.white,
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 8,
                                                    vertical: 8,
                                                  ),
                                                ),
                                                onPressed: () =>
                                                    _updateCart(pid, 1),
                                                child: Text(
                                                  storeType == 'rental_kendaraan'
                                                      ? '+ Sewa'
                                                      : (storeType == 'homestay'
                                                          ? '+ Booking'
                                                          : '+ Beli'),
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                              ),
                                            );
                                          }
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: AppColors.spotifyGreen
                                                  .withValues(alpha: 0.16),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                            ),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  iconSize: 16,
                                                  onPressed: () =>
                                                      _updateCart(pid, -1),
                                                  icon: const Icon(
                                                    Icons.remove_rounded,
                                                  ),
                                                ),
                                                Text(
                                                  '$qty',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                    color: textColor,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                                IconButton(
                                                  visualDensity:
                                                      VisualDensity.compact,
                                                  iconSize: 16,
                                                  onPressed: () =>
                                                      _updateCart(pid, 1),
                                                  icon: const Icon(
                                                    Icons.add_rounded,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            const SizedBox(height: 12),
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
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  border: Border(
                    top: BorderSide(
                      color: AppColors.isDark(context)
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.black.withValues(alpha: 0.08),
                    ),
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
                              fontSize: 11.5,
                            ),
                          ),
                          Text(
                            'Rp ${_cartSubtotal.toStringAsFixed(0)}',
                            style: const TextStyle(
                              color: Color(0xFF22C55E),
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.spotifyGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 12,
                        ),
                      ),
                      onPressed: _openCheckoutSheet,
                      icon: const Icon(Icons.shopping_cart_checkout_rounded),
                      label: const Text(
                        'Checkout',
                        style: TextStyle(fontWeight: FontWeight.w800),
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
    final cardColor = AppColors.card(context);

    return SizedBox(
      height: MediaQuery.of(context).size.height * 0.78,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
            child: Row(
              children: [
                const Icon(Icons.storefront_rounded, color: Color(0xFF0284C7)),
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
                  icon: Icon(Icons.close, color: subtextColor),
                ),
              ],
            ),
          ),
          Divider(height: 1, color: AppColors.highlight(context)),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _messages.isEmpty
                    ? Center(
                        child: Text(
                          'Mulai percakapan dengan pemilik ${widget.storeName}.',
                          style: TextStyle(color: subtextColor),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(14),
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
                              padding: const EdgeInsets.all(11),
                              decoration: BoxDecoration(
                                color: isBuyer
                                    ? const Color(0xFF22C55E)
                                        .withValues(alpha: 0.16)
                                    : const Color(0xFF0EA5E9)
                                        .withValues(alpha: 0.16),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isBuyer
                                      ? const Color(0xFF16A34A)
                                          .withValues(alpha: 0.4)
                                      : const Color(0xFF0284C7)
                                          .withValues(alpha: 0.4),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isBuyer ? 'Anda' : widget.storeName,
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: isBuyer
                                          ? const Color(0xFF15803D)
                                          : const Color(0xFF0284C7),
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    m['body']?.toString() ?? '',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 13.5,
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
              12,
              8,
              12,
              MediaQuery.of(context).viewInsets.bottom + 12,
            ),
            color: cardColor,
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    style: TextStyle(color: textColor),
                    decoration: const InputDecoration(
                      hintText: 'Tulis pesan ke pemilik toko...',
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _sending ? null : _send,
                  child: _sending
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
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
    final bgColor = AppColors.card(context);
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);
    final activeIdx = LyricsService.activeLineIndex(_lines, _elapsed);

    return Container(
      height: MediaQuery.of(context).size.height * 0.78,
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 8, 10),
            child: Row(
              children: [
                const Icon(Icons.mic_rounded, color: Color(0xFF38BDF8)),
                const SizedBox(width: 10),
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
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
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
                  icon: const Icon(Icons.close_rounded),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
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
                              const SizedBox(height: 10),
                              Text(
                                'Lirik untuk lagu ini belum tersedia.',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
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
                                horizontal: 10,
                              ),
                              child: Text(
                                line.text,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: isActive ? 18 : 14.5,
                                  fontWeight: isActive
                                      ? FontWeight.w800
                                      : FontWeight.w500,
                                  color: isActive
                                      ? const Color(0xFF38BDF8)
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
                padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: AppColors.highlight(context)),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      _fmtDuration(_elapsed),
                      style: TextStyle(
                        color: subtextColor,
                        fontWeight: FontWeight.w700,
                        fontSize: 12.5,
                      ),
                    ),
                    Row(
                      children: [
                        TextButton(
                          onPressed: () =>
                              _shiftElapsed(const Duration(seconds: -1)),
                          child: const Text('-1s'),
                        ),
                        IconButton(
                          tooltip: _playing ? 'Jeda Lirik' : 'Lanjutkan Lirik',
                          onPressed: () => setState(() => _playing = !_playing),
                          icon: Icon(
                            _playing
                                ? Icons.pause_circle_filled_rounded
                                : Icons.play_circle_filled_rounded,
                            size: 34,
                            color: const Color(0xFF38BDF8),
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
                          icon: const Icon(Icons.replay_rounded, size: 20),
                        ),
                      ],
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
