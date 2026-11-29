import 'dart:async';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:media_kit/media_kit.dart' as mk;
import 'package:media_kit_video/media_kit_video.dart' as mkv;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';

import '../models/finance_models.dart';
import '../providers/finance_provider.dart';
import '../providers/music_provider.dart';
import '../providers/pos_provider.dart';
import '../services/backend_api_service.dart';
import '../theme/app_theme.dart';
import 'location_picker_dialog.dart';

Future<void> showGoogleMapsReviewQrDialog(
  BuildContext context, {
  required String storeName,
  required String reviewUrl,
}) async {
  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: Text('QR Rating Google Maps • $storeName'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Tunjukkan QR Code ini kepada pelanggan untuk memberi ulasan & rating di Google Maps.',
            style: TextStyle(fontSize: 13),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: QrImageView(
              data: reviewUrl,
              size: 220,
              backgroundColor: Colors.white,
            ),
          ),
          const SizedBox(height: 10),
          SelectableText(
            reviewUrl,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 11.5),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('Tutup'),
        ),
        FilledButton.icon(
          onPressed: () {
            final uri = Uri.tryParse(reviewUrl);
            if (uri != null) {
              unawaited(SharePlus.instance.share(ShareParams(uri: uri)));
            }
          },
          icon: const Icon(Icons.share_rounded, size: 16),
          label: const Text('Bagikan Link'),
        ),
      ],
    ),
  );
}

/// Store Settings, QR Code (Domain & Cafe Table), Online Order Queue (POS),
/// Table Bookings, and Store View Analytics sheet for registered store owners.
Future<void> showStoreSettingsAndQrSheet(BuildContext context) async {
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      builder: (_) => const _StoreManagementSheet(),
    ),
  );
}

class _StoreManagementSheet extends StatefulWidget {
  const _StoreManagementSheet();

  @override
  State<_StoreManagementSheet> createState() => _StoreManagementSheetState();
}

class _StoreManagementSheetState extends State<_StoreManagementSheet> {
  final _api = BackendApiService.instance;
  bool _loading = true;
  bool _saving = false;
  String? _error;

  final _nameCtrl = TextEditingController();
  final _slugCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _addrCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _latCtrl = TextEditingController();
  final _lngCtrl = TextEditingController();
  final _tablesCtrl = TextEditingController(text: '10');
  final _mapsReviewCtrl = TextEditingController();
  final _hoursCtrl = TextEditingController();
  final _pinCtrl = TextEditingController();
  final _voucherCodeCtrl = TextEditingController();
  final _voucherValCtrl = TextEditingController();
  final _boostTitleCtrl = TextEditingController();
  final _boostDescCtrl = TextEditingController();
  final _boostUrlCtrl = TextEditingController();
  final _wifiSsidCtrl = TextEditingController();
  final _wifiPassCtrl = TextEditingController();
  final _availTablesCtrl = TextEditingController(text: '0');
  final _tableNoteCtrl = TextEditingController();
  final _modifiersCtrl = TextEditingController(
    text: 'Hot, Ice, Less Sugar, Normal Sugar, Extra Shot, Oat Milk',
  );

  String _storeType = 'coffeeshop';
  String _qrTable = '';
  String _qrMode = 'menu'; // menu | maps_review
  bool _isOpen = true;
  bool _showOnHome = true;
  bool _enableOrderTracking = true;
  bool _enableWaiterCall = true;
  bool _enableWifiInfo = false;
  bool _enableTableStatus = true;
  bool _hasPowerOutlets = true;
  bool _hasSmokingArea = false;
  bool _enableMenuModifiers = true;
  bool _enableJukeboxQueue = true;
  int _selectedSectionIdx = 0;
  bool _hasStaffPin = false;
  String? _qrisImageUrl;
  String _voucherType = 'percent';
  String _boostMediaType = 'image';
  String? _boostFilePath;

  Map<String, dynamic> _analytics = const {};
  List<Map<String, dynamic>> _orders = const [];
  List<Map<String, dynamic>> _bookings = const [];
  List<Map<String, dynamic>> _customers = const [];
  List<Map<String, dynamic>> _vouchers = const [];
  List<Map<String, dynamic>> _jukeboxRequests = const [];
  List<Map<String, dynamic>> _waiterCalls = const [];
  List<Map<String, dynamic>> _boostAds = const [];
  List<Map<String, dynamic>> _cloudFinance = const [];
  List<Map<String, dynamic>> _buyerChats = const [];
  int? _selectedBuyerId;
  final _ownerChatReplyCtrl = TextEditingController();
  bool _sendingOwnerChat = false;
  Timer? _addrDebounce;
  Timer? _livePollTimer;
  List<PlaceSuggestion> _addrSuggestions = const [];
  bool _searchingAddr = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
    _livePollTimer = Timer.periodic(
      const Duration(seconds: 20),
      (_) => unawaited(_pollIncomingUpdates()),
    );
  }

  @override
  void dispose() {
    _livePollTimer?.cancel();
    _addrDebounce?.cancel();
    _nameCtrl.dispose();
    _slugCtrl.dispose();
    _descCtrl.dispose();
    _addrCtrl.dispose();
    _waCtrl.dispose();
    _latCtrl.dispose();
    _lngCtrl.dispose();
    _tablesCtrl.dispose();
    _mapsReviewCtrl.dispose();
    _hoursCtrl.dispose();
    _pinCtrl.dispose();
    _voucherCodeCtrl.dispose();
    _voucherValCtrl.dispose();
    _boostTitleCtrl.dispose();
    _boostDescCtrl.dispose();
    _boostUrlCtrl.dispose();
    _wifiSsidCtrl.dispose();
    _wifiPassCtrl.dispose();
    _availTablesCtrl.dispose();
    _tableNoteCtrl.dispose();
    _modifiersCtrl.dispose();
    _ownerChatReplyCtrl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    final token = await _api.getToken();
    if (token == null || token.isEmpty) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Silakan login akun cloud di Profil & Setting untuk mengelola Toko Online.';
      });
      return;
    }

    final data = await _api.fetchMyStore();
    if (!mounted) return;
    if (data != null && data['store'] is Map<String, dynamic>) {
      final st = data['store'] as Map<String, dynamic>;
      _nameCtrl.text = st['name']?.toString() ?? '';
      _slugCtrl.text = st['slug']?.toString() ?? '';
      _descCtrl.text = st['description']?.toString() ?? '';
      _addrCtrl.text = st['address']?.toString() ?? '';
      _waCtrl.text = st['whatsapp_number']?.toString() ?? '';
      _latCtrl.text = st['latitude']?.toString() ?? '';
      _lngCtrl.text = st['longitude']?.toString() ?? '';
      _tablesCtrl.text = (st['tables_count'] ?? 10).toString();
      _mapsReviewCtrl.text = st['google_maps_review_url']?.toString() ?? '';
      _hoursCtrl.text = st['opening_hours']?.toString() ?? '';
      _isOpen = st['is_open'] != false;
      _showOnHome = st['show_on_home'] != false;
      _enableOrderTracking = st['enable_order_tracking'] != false;
      _enableWaiterCall = st['enable_waiter_call'] != false;
      _enableWifiInfo = st['enable_wifi_info'] == true;
      _wifiSsidCtrl.text = st['wifi_ssid']?.toString() ?? '';
      _wifiPassCtrl.text = st['wifi_password']?.toString() ?? '';
      _enableTableStatus = st['enable_table_status'] != false;
      _availTablesCtrl.text = (st['available_tables_count'] ?? 0).toString();
      _hasPowerOutlets = st['has_power_outlets'] != false;
      _hasSmokingArea = st['has_smoking_area'] == true;
      _tableNoteCtrl.text = st['table_status_note']?.toString() ?? '';
      _enableMenuModifiers = st['enable_menu_modifiers'] != false;
      final mods = (st['menu_modifiers'] as List<dynamic>? ?? const [])
          .map((e) => e.toString().trim())
          .where((e) => e.isNotEmpty)
          .toList();
      if (mods.isNotEmpty) {
        _modifiersCtrl.text = mods.join(', ');
      }
      _enableJukeboxQueue = st['enable_jukebox_queue'] != false;
      _qrisImageUrl = st['qris_image_url']?.toString();
      _hasStaffPin = data['has_staff_pin'] == true;
      _storeType = st['store_type']?.toString() ?? 'coffeeshop';

      _analytics = (data['analytics'] as Map<String, dynamic>?) ?? const {};
      _orders = (data['orders'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _bookings = (data['bookings'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _customers = (data['customers'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _vouchers = (data['vouchers'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _jukeboxRequests = (data['jukebox_requests'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _waiterCalls = (data['waiter_calls'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _boostAds = (data['boost_ads'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      _cloudFinance = (data['finance_entries'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
    }
    final chats = await _api.fetchOwnerStoreChats();
    if (!mounted) return;
    setState(() {
      _buyerChats = chats;
      _loading = false;
    });
  }

  Future<void> _pollIncomingUpdates() async {
    if (_loading || _saving) return;
    final token = await _api.getToken();
    if (token == null || token.isEmpty) return;

    final prevOrdersCount = _orders.length;
    final prevPendingCalls =
        _waiterCalls.where((c) => c['status'] == 'pending').length;
    final prevUnreadChats = _buyerChats.fold<int>(
      0,
      (sum, c) => sum + ((c['unread_count'] as num?)?.toInt() ?? 0),
    );

    final data = await _api.fetchMyStore();
    final chats = await _api.fetchOwnerStoreChats();
    if (!mounted) return;

    final nextOrders = (data?['orders'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final nextCalls = (data?['waiter_calls'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .toList();
    final nextPendingCalls =
        nextCalls.where((c) => c['status'] == 'pending').length;
    final nextUnreadChats = chats.fold<int>(
      0,
      (sum, c) => sum + ((c['unread_count'] as num?)?.toInt() ?? 0),
    );

    setState(() {
      if (data != null) {
        _orders = nextOrders;
        _waiterCalls = nextCalls;
      }
      _buyerChats = chats;
    });

    final hasNewOrder = nextOrders.length > prevOrdersCount;
    final hasNewCall = nextPendingCalls > prevPendingCalls;
    final hasNewChat = nextUnreadChats > prevUnreadChats;
    if (hasNewOrder || hasNewCall || hasNewChat) {
      unawaited(SystemSound.play(SystemSoundType.alert));
      final msg = hasNewCall
          ? 'Panggilan Meja / Minta Bill baru masuk!'
          : (hasNewOrder
              ? 'Pesanan baru masuk ke Antrean Order!'
              : 'Pesan baru dari pembeli!');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppColors.spotifyGreen,
          content: Text(
            msg,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ),
      );
    }
  }

  Future<void> _saveAndSyncPosProducts() async {
    if (_nameCtrl.text.trim().length < 2 || _slugCtrl.text.trim().length < 3) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nama toko dan domain (min. 3 huruf) wajib diisi.')),
      );
      return;
    }
    setState(() => _saving = true);
    final pos = context.read<PosProvider>();
    final productsPayload = pos.products
        .map(
          (prod) => {
            'client_uid': prod.id,
            'name': prod.name,
            'category': prod.category,
            'price': prod.price,
            'stock': prod.stock,
            'unit': prod.unit,
            if (prod.attributes.isNotEmpty) 'attributes': prod.attributes,
            'is_active': prod.isActive,
          },
        )
        .toList();

    final err = await _api.upsertMyStore(
      name: _nameCtrl.text,
      slug: _slugCtrl.text,
      storeType: _storeType,
      description: _descCtrl.text,
      address: _addrCtrl.text,
      latitude: double.tryParse(_latCtrl.text.trim()),
      longitude: double.tryParse(_lngCtrl.text.trim()),
      whatsappNumber: _waCtrl.text,
      tablesCount: int.tryParse(_tablesCtrl.text.trim()) ?? 0,
      googleMapsReviewUrl: _mapsReviewCtrl.text,
      openingHours: _hoursCtrl.text,
      isOpen: _isOpen,
      showOnHome: _showOnHome,
      enableOrderTracking: _enableOrderTracking,
      enableWaiterCall: _enableWaiterCall,
      enableWifiInfo: _enableWifiInfo,
      wifiSsid: _wifiSsidCtrl.text,
      wifiPassword: _wifiPassCtrl.text,
      enableTableStatus: _enableTableStatus,
      availableTablesCount: int.tryParse(_availTablesCtrl.text.trim()) ?? 0,
      hasPowerOutlets: _hasPowerOutlets,
      hasSmokingArea: _hasSmokingArea,
      tableStatusNote: _tableNoteCtrl.text,
      enableMenuModifiers: _enableMenuModifiers,
      menuModifiers: _modifiersCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      enableJukeboxQueue: _enableJukeboxQueue,
      staffPin: _pinCtrl.text.trim().isEmpty ? null : _pinCtrl.text.trim(),
      products: productsPayload,
    );
    if (!mounted) return;
    if (err == null) {
      await pos.updateBusinessProfile(
        pos.profile.copyWith(storeName: _nameCtrl.text.trim()),
      );
      if (!mounted) return;
    }
    setState(() => _saving = false);
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      _pinCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan toko & produk POS tersinkron!')),
      );
      await _load();
    }
  }

  Future<void> _pickAndUploadQris() async {
    final res = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp'],
    );
    final path = res.isEmpty ? null : res.first.path;
    if (path == null || path.isEmpty) return;
    final err = await _api.uploadStoreQris(path);
    if (!mounted) return;
    if (err != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gambar QRIS toko berhasil diunggah!')),
      );
      await _load();
    }
  }

  Future<void> _syncFinanceToCloud() async {
    final fin = context.read<FinanceProvider>();
    final payload = fin.entries
        .take(250)
        .map(
          (e) => {
            'client_uid': e.id,
            'entry_type': e.isIncome ? 'income' : 'expense',
            'category': e.category,
            'amount': e.amount,
            'payment_account': e.paymentAccount,
            'description': e.title,
            'occurred_at': e.date.toIso8601String(),
          },
        )
        .toList();
    final synced = await _api.syncStoreFinance(payload);
    if (!mounted) return;
    if (synced != null) {
      setState(() => _cloudFinance = synced);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${synced.length} entri keuangan tersinkron ke Cloud!')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal sinkronisasi keuangan.')),
      );
    }
  }

  String get _qrTargetUrl {
    if (_qrMode == 'maps_review') {
      return _mapsReviewCtrl.text.trim();
    }
    final slug = _slugCtrl.text.trim().toLowerCase();
    final base = 'https://mediacenter.ordr.my.id/$slug';
    if (_qrTable.isEmpty) return base;
    return '$base?meja=${Uri.encodeQueryComponent(_qrTable)}';
  }

  Future<void> _exportQrPdf() async {
    final slug = _slugCtrl.text.trim().toLowerCase();
    if (slug.isEmpty) return;
    final doc = pw.Document();
    final url = _qrTargetUrl;
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a5,
        build: (_) => pw.Center(
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(
                _nameCtrl.text.trim().isEmpty ? slug : _nameCtrl.text.trim(),
                style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
              ),
              if (_qrTable.isNotEmpty) ...[
                pw.SizedBox(height: 6),
                pw.Text('Meja $_qrTable', style: const pw.TextStyle(fontSize: 16)),
              ],
              pw.SizedBox(height: 18),
              pw.BarcodeWidget(
                barcode: pw.Barcode.qrCode(),
                data: url,
                width: 200,
                height: 200,
              ),
              pw.SizedBox(height: 14),
              pw.Text('Scan untuk melihat menu & order:', style: const pw.TextStyle(fontSize: 12)),
              pw.Text(url, style: const pw.TextStyle(fontSize: 11)),
            ],
          ),
        ),
      ),
    );
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'qr-$slug${_qrTable.isEmpty ? '' : '-meja-$_qrTable'}.pdf'));
    await file.writeAsBytes(await doc.save());
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'application/pdf')],
        subject: 'QR Menu ${_nameCtrl.text}',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 840;
    final pendingCallsCount =
        _waiterCalls.where((c) => c['status'] == 'pending').length;

    final pages = <Widget>[
      // Tab 1: Pengaturan Toko
      ListView(
        padding: const EdgeInsets.all(20),
        children: [
          SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Status Toko Buka'),
                                  subtitle: const Text('Tampilkan badge BUKA / TUTUP di storefront & discovery'),
                                  value: _isOpen,
                                  onChanged: (v) => setState(() => _isOpen = v),
                                ),
                                SwitchListTile(
                                  contentPadding: EdgeInsets.zero,
                                  title: const Text('Tampilkan Toko di Halaman Home'),
                                  subtitle: const Text('Tampilkan card toko & produk Anda di halaman Home aplikasi'),
                                  value: _showOnHome,
                                  onChanged: (v) => setState(() => _showOnHome = v),
                                ),
                                TextField(
                                  controller: _nameCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Nama Toko (tampil di Home & Storefront)',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _slugCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Domain Toko',
                                    prefixText: 'https://mediacenter.ordr.my.id/',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _storeType,
                                  decoration: const InputDecoration(labelText: 'Jenis Toko'),
                                  items: const [
                                    DropdownMenuItem(value: 'coffeeshop', child: Text('Coffeeshop / Cafe')),
                                    DropdownMenuItem(value: 'resto', child: Text('Restoran / Kuliner')),
                                    DropdownMenuItem(value: 'rental_kendaraan', child: Text('Rental Mobil / Motor')),
                                    DropdownMenuItem(value: 'homestay', child: Text('Homestay / Kost / Kontrakan')),
                                    DropdownMenuItem(value: 'retail', child: Text('Retail / Minimarket')),
                                    DropdownMenuItem(value: 'jasa', child: Text('Jasa')),
                                    DropdownMenuItem(value: 'umum', child: Text('Umum')),
                                  ],
                                  onChanged: (v) => setState(() => _storeType = v ?? 'umum'),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _addrCtrl,
                                  onChanged: (val) {
                                    _addrDebounce?.cancel();
                                    _addrDebounce = Timer(
                                      const Duration(milliseconds: 450),
                                      () async {
                                        if (!mounted) return;
                                        if (val.trim().length < 3) {
                                          setState(
                                            () => _addrSuggestions = const [],
                                          );
                                          return;
                                        }
                                        setState(() => _searchingAddr = true);
                                        final list =
                                            await OsmNominatimHelper.searchPlaces(
                                          val,
                                        );
                                        if (!mounted) return;
                                        setState(() {
                                          _addrSuggestions = list;
                                          _searchingAddr = false;
                                        });
                                      },
                                    );
                                  },
                                  decoration: InputDecoration(
                                    labelText: 'Alamat Toko (ketik untuk saran lokasi)',
                                    suffixIcon: _searchingAddr
                                        ? const Padding(
                                            padding: EdgeInsets.all(12),
                                            child: SizedBox(
                                              width: 16,
                                              height: 16,
                                              child: CircularProgressIndicator(
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          )
                                        : IconButton(
                                            tooltip: 'Pilih dari Peta (Maps)',
                                            icon: const Icon(
                                              Icons.map_rounded,
                                              color: Color(0xFF0284C7),
                                            ),
                                            onPressed: () async {
                                              final picked =
                                                  await showMapLocationPickerDialog(
                                                context,
                                                initialLat: double.tryParse(
                                                  _latCtrl.text.trim(),
                                                ),
                                                initialLng: double.tryParse(
                                                  _lngCtrl.text.trim(),
                                                ),
                                                initialAddress: _addrCtrl.text,
                                              );
                                              if (picked != null && mounted) {
                                                setState(() {
                                                  _addrCtrl.text =
                                                      picked.displayName;
                                                  _latCtrl.text = picked.lat
                                                      .toStringAsFixed(6);
                                                  _lngCtrl.text = picked.lng
                                                      .toStringAsFixed(6);
                                                  _addrSuggestions = const [];
                                                });
                                              }
                                            },
                                          ),
                                  ),
                                ),
                                if (_addrSuggestions.isNotEmpty)
                                  Container(
                                    constraints:
                                        const BoxConstraints(maxHeight: 160),
                                    margin: const EdgeInsets.only(top: 4),
                                    decoration: BoxDecoration(
                                      color: AppColors.card(context),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(
                                        color: AppColors.highlight(context),
                                      ),
                                    ),
                                    child: ListView.separated(
                                      shrinkWrap: true,
                                      itemCount: _addrSuggestions.length,
                                      separatorBuilder: (_, _) =>
                                          const Divider(height: 1),
                                      itemBuilder: (_, idx) {
                                        final s = _addrSuggestions[idx];
                                        return ListTile(
                                          dense: true,
                                          leading: const Icon(
                                            Icons.location_on_outlined,
                                            size: 18,
                                          ),
                                          title: Text(
                                            s.displayName,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontSize: 12),
                                          ),
                                          onTap: () {
                                            setState(() {
                                              _addrCtrl.text = s.displayName;
                                              _latCtrl.text =
                                                  s.lat.toStringAsFixed(6);
                                              _lngCtrl.text =
                                                  s.lng.toStringAsFixed(6);
                                              _addrSuggestions = const [];
                                            });
                                          },
                                        );
                                      },
                                    ),
                                  ),
                                const SizedBox(height: 6),
                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: OutlinedButton.icon(
                                    onPressed: () async {
                                      final picked =
                                          await showMapLocationPickerDialog(
                                        context,
                                        initialLat: double.tryParse(
                                          _latCtrl.text.trim(),
                                        ),
                                        initialLng: double.tryParse(
                                          _lngCtrl.text.trim(),
                                        ),
                                        initialAddress: _addrCtrl.text,
                                      );
                                      if (picked != null && mounted) {
                                        setState(() {
                                          _addrCtrl.text = picked.displayName;
                                          _latCtrl.text =
                                              picked.lat.toStringAsFixed(6);
                                          _lngCtrl.text =
                                              picked.lng.toStringAsFixed(6);
                                          _addrSuggestions = const [];
                                        });
                                      }
                                    },
                                    icon: const Icon(Icons.map_rounded, size: 17),
                                    label: const Text('Pilih Lokasi di Peta (Maps)'),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _hoursCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Jam Operasional (mis. 08:00 - 22:00)',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _waCtrl,
                                  keyboardType: TextInputType.phone,
                                  decoration: const InputDecoration(labelText: 'No. WhatsApp Toko'),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _mapsReviewCtrl,
                                  decoration: const InputDecoration(
                                    labelText: 'Link Google Maps Review (untuk QR Rating)',
                                    hintText: 'https://g.page/r/.../review',
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _latCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                        decoration: const InputDecoration(labelText: 'Latitude GPS'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: TextField(
                                        controller: _lngCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                                        decoration: const InputDecoration(labelText: 'Longitude GPS'),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_storeType == 'coffeeshop' || _storeType == 'resto') ...[
                                  const SizedBox(height: 8),
                                  TextField(
                                    controller: _tablesCtrl,
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(labelText: 'Jumlah Meja (Cafe/Resto)'),
                                  ),
                                ],
                                const SizedBox(height: 16),
                                Card(
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Fitur Pengunjung Kafe & Customer',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        const Text(
                                          'Aktifkan atau nonaktifkan fitur yang tampil untuk pengunjung di halaman toko & QR Meja.',
                                          style: TextStyle(fontSize: 12),
                                        ),
                                        const Divider(),
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('1. Pelacakan Status Pesanan'),
                                          subtitle: const Text('Pelanggan dapat melacak status Menunggu / Dibuat / Siap'),
                                          value: _enableOrderTracking,
                                          onChanged: (v) => setState(() => _enableOrderTracking = v),
                                        ),
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('2. Tombol Panggil Pelayan / Minta Bill'),
                                          subtitle: const Text('Pelanggan bisa memanggil pelayan dari meja ke kasir POS'),
                                          value: _enableWaiterCall,
                                          onChanged: (v) => setState(() => _enableWaiterCall = v),
                                        ),
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('3. Info & QR Wi-Fi Pengunjung'),
                                          subtitle: const Text('Tampilkan nama Wi-Fi, tombol salin sandi, & QR Connect'),
                                          value: _enableWifiInfo,
                                          onChanged: (v) => setState(() => _enableWifiInfo = v),
                                        ),
                                        if (_enableWifiInfo) ...[
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller: _wifiSsidCtrl,
                                                  decoration: const InputDecoration(labelText: 'Nama Wi-Fi (SSID)'),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                child: TextField(
                                                  controller: _wifiPassCtrl,
                                                  decoration: const InputDecoration(labelText: 'Password Wi-Fi'),
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('4. Status Meja Kosong, Colokan & Smoking'),
                                          subtitle: const Text('Info ketersediaan meja & fasilitas kerja (WFC)'),
                                          value: _enableTableStatus,
                                          onChanged: (v) => setState(() => _enableTableStatus = v),
                                        ),
                                        if (_enableTableStatus) ...[
                                          Row(
                                            children: [
                                              Expanded(
                                                child: TextField(
                                                  controller: _availTablesCtrl,
                                                  keyboardType: TextInputType.number,
                                                  decoration: const InputDecoration(labelText: 'Sisa Meja Kosong'),
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              Expanded(
                                                flex: 2,
                                                child: TextField(
                                                  controller: _tableNoteCtrl,
                                                  decoration: const InputDecoration(
                                                    labelText: 'Catatan Meja (cth: Indoor AC)',
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Expanded(
                                                child: CheckboxListTile(
                                                  contentPadding: EdgeInsets.zero,
                                                  title: const Text('Ada Colokan', style: TextStyle(fontSize: 13)),
                                                  value: _hasPowerOutlets,
                                                  onChanged: (v) => setState(() => _hasPowerOutlets = v == true),
                                                ),
                                              ),
                                              Expanded(
                                                child: CheckboxListTile(
                                                  contentPadding: EdgeInsets.zero,
                                                  title: const Text('Area Smoking', style: TextStyle(fontSize: 13)),
                                                  value: _hasSmokingArea,
                                                  onChanged: (v) => setState(() => _hasSmokingArea = v == true),
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('5. Kustomisasi Menu (Modifiers)'),
                                          subtitle: const Text('Chip cepat saat checkout (Hot/Ice, Less Sugar, dll)'),
                                          value: _enableMenuModifiers,
                                          onChanged: (v) => setState(() => _enableMenuModifiers = v),
                                        ),
                                        if (_enableMenuModifiers) ...[
                                          TextField(
                                            controller: _modifiersCtrl,
                                            decoration: const InputDecoration(
                                              labelText: 'Opsi Modifiers (pisahkan dengan koma)',
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                        ],
                                        SwitchListTile(
                                          contentPadding: EdgeInsets.zero,
                                          title: const Text('6. Antrean Lagu Jukebox & Voting'),
                                          subtitle: const Text('Pengunjung dapat melihat antrean lagu & memberi upvote'),
                                          value: _enableJukeboxQueue,
                                          onChanged: (v) => setState(() => _enableJukeboxQueue = v),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _pinCtrl,
                                  keyboardType: TextInputType.number,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: _hasStaffPin
                                        ? 'Ganti PIN Owner / Staff (4-8 digit, kosongkan jika tetap)'
                                        : 'Set PIN Owner / Mode Kasir (4-8 digit, opsional)',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton.icon(
                                        onPressed: _pickAndUploadQris,
                                        icon: const Icon(Icons.qr_code_scanner_rounded),
                                        label: Text(_qrisImageUrl != null ? 'Ganti Gambar QRIS' : 'Upload QRIS Toko'),
                                      ),
                                    ),
                                  ],
                                ),
                                if (_qrisImageUrl != null) ...[
                                  const SizedBox(height: 8),
                                  Text(
                                    'QRIS aktif terpasang di halaman storefront.',
                                    style: TextStyle(fontSize: 12, color: Colors.green.shade300),
                                  ),
                                ],
                                const SizedBox(height: 14),
                                FilledButton.icon(
                                  onPressed: _saving ? null : _saveAndSyncPosProducts,
                                  icon: const Icon(Icons.cloud_upload_rounded),
                                  label: Text(_saving ? 'Menyimpan...' : 'Simpan Toko & Sinkron Produk POS'),
                                ),
                              ],
                            ),

                            // Tab 2: QR Code Menu, Meja & Google Maps Rating
                            ListView(
                              padding: const EdgeInsets.all(20),
                              children: [
                                SegmentedButton<String>(
                                  segments: const [
                                    ButtonSegment(value: 'menu', label: Text('QR Menu / Meja')),
                                    ButtonSegment(value: 'maps_review', label: Text('QR Rating Maps')),
                                  ],
                                  selected: {_qrMode},
                                  onSelectionChanged: (s) => setState(() => _qrMode = s.first),
                                ),
                                const SizedBox(height: 14),
                                if (_qrMode == 'menu' && _slugCtrl.text.trim().isEmpty)
                                  const Text('Simpan domain toko di tab Pengaturan Toko terlebih dahulu.')
                                else if (_qrMode == 'maps_review' && _mapsReviewCtrl.text.trim().isEmpty)
                                  const Text('Isi "Link Google Maps Review" di tab Pengaturan Toko untuk menampilkan & mencetak QR Rating Google Maps.')
                                else ...[
                                  if (_qrMode == 'menu' && (_storeType == 'coffeeshop' || _storeType == 'resto'))
                                    DropdownButtonFormField<String>(
                                      initialValue: _qrTable,
                                      decoration: const InputDecoration(labelText: 'Pilih Meja (Opsional untuk Cafe)'),
                                      items: [
                                        const DropdownMenuItem(value: '', child: Text('Menu Umum (Tanpa Meja)')),
                                        for (int m = 1; m <= (int.tryParse(_tablesCtrl.text) ?? 10).clamp(1, 50); m++)
                                          DropdownMenuItem(value: '$m', child: Text('Meja $m')),
                                      ],
                                      onChanged: (v) => setState(() => _qrTable = v ?? ''),
                                    ),
                                  const SizedBox(height: 16),
                                  Center(
                                    child: Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      child: QrImageView(
                                        data: _qrTargetUrl,
                                        size: 210,
                                        backgroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  SelectableText(
                                    _qrTargetUrl,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 16),
                                  FilledButton.icon(
                                    onPressed: _exportQrPdf,
                                    icon: const Icon(Icons.print_rounded),
                                    label: Text(
                                      _qrMode == 'maps_review'
                                          ? 'Cetak / Bagikan PDF QR Rating Maps'
                                          : 'Cetak / Bagikan PDF QR Menu',
                                    ),
                                  ),
                                ],
                              ],
                            ),

                            // Tab 3: Antrean Order Online POS & Booking
                            ListView(
                              padding: const EdgeInsets.all(14),
                              children: [
                                if (_waiterCalls.isNotEmpty) ...[
                                  Text(
                                    'Panggilan Pelayan / Minta Bill (${_waiterCalls.where((c) => c['status'] == 'pending').length} aktif)',
                                    style: const TextStyle(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 6),
                                  for (final wc in _waiterCalls.take(8))
                                    Card(
                                      color: wc['status'] == 'pending'
                                          ? Colors.amber.withValues(alpha: 0.14)
                                          : null,
                                      child: ListTile(
                                        dense: true,
                                        leading: Icon(
                                          wc['call_type'] == 'bill'
                                              ? Icons.receipt_long_rounded
                                              : Icons.notifications_active_rounded,
                                          color: wc['status'] == 'pending'
                                              ? Colors.amber
                                              : null,
                                        ),
                                        title: Text(
                                          'Meja ${wc['table_number']} • ${(wc['call_type'] ?? 'waiter').toString().toUpperCase()}',
                                          style: const TextStyle(fontWeight: FontWeight.w700),
                                        ),
                                        subtitle: wc['notes'] != null
                                            ? Text(wc['notes'].toString())
                                            : null,
                                        trailing: wc['status'] == 'pending'
                                            ? FilledButton(
                                                onPressed: () async {
                                                  final id = (wc['id'] as num?)?.toInt() ?? 0;
                                                  if (id <= 0) return;
                                                  await _api.updateStoreWaiterCallStatus(id, 'handled');
                                                  if (!mounted) return;
                                                  await _load();
                                                },
                                                child: const Text('Selesai'),
                                              )
                                            : const Text('Selesai', style: TextStyle(fontSize: 12)),
                                      ),
                                    ),
                                  const Divider(height: 20),
                                ],
                                Text('Antrean Order Online (${_orders.length})',
                                    style: const TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                if (_orders.isEmpty)
                                  const Text('Belum ada pesanan online masuk.')
                                else
                                  for (final ord in _orders)
                                    Card(
                                      child: ListTile(
                                        title: Text('${ord['order_code']} • ${ord['customer_name']}'),
                                        subtitle: Text(
                                          'WA: ${ord['customer_whatsapp']}'
                                          '${ord['table_number'] != null ? ' • ${ord['table_number']}' : ''}\n'
                                          'Total: Rp ${ord['total_amount']} • Status: ${ord['status']}',
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Kirim status ke WhatsApp',
                                              icon: const Icon(Icons.chat_rounded, color: Color(0xFF25D366)),
                                              onPressed: () {
                                                final rawWa = (ord['customer_whatsapp']?.toString() ?? '')
                                                    .replaceAll(RegExp(r'[^0-9]'), '');
                                                if (rawWa.isEmpty) return;
                                                final wa = rawWa.startsWith('0')
                                                    ? '62${rawWa.substring(1)}'
                                                    : rawWa;
                                                final msg = Uri.encodeComponent(
                                                  'Halo ${ord['customer_name']}, pesanan ${ord['order_code']} di ${_nameCtrl.text} berstatus: ${ord['status']}. Terima kasih!',
                                                );
                                                final uri = Uri.parse('https://wa.me/$wa?text=$msg');
                                                unawaited(SharePlus.instance.share(ShareParams(uri: uri)));
                                              },
                                            ),
                                            PopupMenuButton<String>(
                                              onSelected: (st) async {
                                                final id = (ord['id'] as num?)?.toInt() ?? 0;
                                                if (id <= 0) return;
                                                await _api.updateStoreOrderStatus(id, st);
                                                if (!mounted) return;
                                                if (st == 'completed') {
                                                  final total = (ord['total_amount'] as num?)?.toDouble() ?? 0;
                                                  if (total > 0) {
                                                    await context.read<FinanceProvider>().saveEntry(
                                                          FinanceEntry(
                                                            id: 'store_order_$id',
                                                            type: FinanceEntryType.income,
                                                            title: 'Order Web ${ord['order_code']} (${ord['customer_name']})',
                                                            category: 'Penjualan POS',
                                                            amount: total,
                                                            paymentAccount: 'QRIS / E-Wallet',
                                                            date: DateTime.now(),
                                                            source: FinanceEntrySource.posOrder,
                                                            referenceId: 'store_order_$id',
                                                          ),
                                                        );
                                                  }
                                                }
                                                if (!mounted) return;
                                                await _load();
                                              },
                                              itemBuilder: (_) => const [
                                                PopupMenuItem(value: 'preparing', child: Text('Proses')),
                                                PopupMenuItem(value: 'completed', child: Text('Selesai (+ Keuangan)')),
                                                PopupMenuItem(value: 'cancelled', child: Text('Batalkan')),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                const SizedBox(height: 14),
                                Text('Booking Meja (${_bookings.length})',
                                    style: const TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                if (_bookings.isEmpty)
                                  const Text('Belum ada booking meja.')
                                else
                                  for (final b in _bookings)
                                    Card(
                                      child: ListTile(
                                        title: Text('${b['customer_name']} • ${b['table_number']}'),
                                        subtitle: Text(
                                          'WA: ${b['customer_whatsapp']} • ${b['guests_count']} tamu • ${b['status']}',
                                        ),
                                      ),
                                    ),
                              ],
                            ),

                            // Tab 4: Voucher Promo & Cafe Jukebox
                            ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                const Text('Voucher Promo Toko', style: TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextField(
                                        controller: _voucherCodeCtrl,
                                        decoration: const InputDecoration(labelText: 'Kode (mis. KOPI10)'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 110,
                                      child: DropdownButtonFormField<String>(
                                        initialValue: _voucherType,
                                        items: const [
                                          DropdownMenuItem(value: 'percent', child: Text('%')),
                                          DropdownMenuItem(value: 'fixed', child: Text('Rp')),
                                        ],
                                        onChanged: (v) => setState(() => _voucherType = v ?? 'percent'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 90,
                                      child: TextField(
                                        controller: _voucherValCtrl,
                                        keyboardType: TextInputType.number,
                                        decoration: const InputDecoration(labelText: 'Nilai'),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                FilledButton.icon(
                                  onPressed: () async {
                                    final val = double.tryParse(_voucherValCtrl.text.trim()) ?? 0;
                                    if (_voucherCodeCtrl.text.trim().length < 3 || val <= 0) return;
                                    final err = await _api.createStoreVoucher(
                                      code: _voucherCodeCtrl.text,
                                      discountType: _voucherType,
                                      discountValue: val,
                                    );
                                    if (!mounted) return;
                                    if (err != null) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                                    } else {
                                      _voucherCodeCtrl.clear();
                                      _voucherValCtrl.clear();
                                      await _load();
                                    }
                                  },
                                  icon: const Icon(Icons.local_offer_rounded),
                                  label: const Text('Tambah Voucher'),
                                ),
                                const SizedBox(height: 8),
                                for (final v in _vouchers)
                                  ListTile(
                                    dense: true,
                                    title: Text('${v['code']} (${v['discount_type'] == 'percent' ? '${v['discount_value']}%' : 'Rp ${v['discount_value']}'})'),
                                    subtitle: Text('Dipakai ${v['used_count'] ?? 0}x'),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                                      onPressed: () async {
                                        final id = (v['id'] as num?)?.toInt() ?? 0;
                                        if (id > 0) {
                                          await _api.deleteStoreVoucher(id);
                                          if (!mounted) return;
                                          await _load();
                                        }
                                      },
                                    ),
                                  ),
                                const Divider(height: 24),
                                Row(
                                  children: [
                                    const Expanded(
                                      child: Text('Cafe Jukebox (Request Lagu)', style: TextStyle(fontWeight: FontWeight.w800)),
                                    ),
                                    TextButton.icon(
                                      onPressed: () async {
                                        final track = context.read<MusicProvider>().currentTrack;
                                        await _api.updateStoreNowPlaying(
                                          track?.title ?? 'Tidak ada lagu diputar',
                                          track?.artist,
                                        );
                                        if (!mounted) return;
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          const SnackBar(content: Text('Info lagu sedang diputar disinkronkan ke storefront!')),
                                        );
                                      },
                                      icon: const Icon(Icons.music_note_rounded, size: 16),
                                      label: const Text('Sync Now Playing'),
                                    ),
                                  ],
                                ),
                                if (_jukeboxRequests.isEmpty)
                                  const Text('Belum ada request lagu dari pelanggan.')
                                else
                                  for (final jq in _jukeboxRequests)
                                    Card(
                                      child: ListTile(
                                        title: Text('${jq['song_title']}'),
                                        subtitle: Text(
                                          '${jq['artist_name'] ?? '-'} • Dari: ${jq['requester_name']} (${jq['table_number'] ?? 'Takeaway'}) • ${jq['status']}',
                                        ),
                                        trailing: PopupMenuButton<String>(
                                          onSelected: (st) async {
                                            final id = (jq['id'] as num?)?.toInt() ?? 0;
                                            if (id > 0) {
                                              await _api.updateJukeboxStatus(id, st);
                                              if (!mounted) return;
                                              await _load();
                                            }
                                          },
                                          itemBuilder: (_) => const [
                                            PopupMenuItem(value: 'approved', child: Text('Setujui')),
                                            PopupMenuItem(value: 'played', child: Text('Sudah Diputar')),
                                            PopupMenuItem(value: 'rejected', child: Text('Tolak')),
                                          ],
                                        ),
                                      ),
                                    ),
                              ],
                            ),

                            // Tab 5: Keuangan Cloud & Self-Service Boost Toko
                            ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                const Text('Sinkronisasi Keuangan Cloud', style: TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                Text('Entri tersimpan di cloud: ${_cloudFinance.length}', style: const TextStyle(fontSize: 12.5)),
                                const SizedBox(height: 8),
                                FilledButton.icon(
                                  onPressed: _syncFinanceToCloud,
                                  icon: const Icon(Icons.sync_rounded),
                                  label: const Text('Sinkronkan Keuangan POS ke Cloud'),
                                ),
                                const Divider(height: 24),
                                const Text('Ajukan Iklan Boost Toko (Self-Service)', style: TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _boostTitleCtrl,
                                  decoration: const InputDecoration(labelText: 'Judul Promo / Iklan'),
                                ),
                                const SizedBox(height: 8),
                                TextField(
                                  controller: _boostDescCtrl,
                                  decoration: const InputDecoration(labelText: 'Deskripsi Singkat'),
                                ),
                                const SizedBox(height: 8),
                                DropdownButtonFormField<String>(
                                  initialValue: _boostMediaType,
                                  decoration: const InputDecoration(labelText: 'Tipe Media'),
                                  items: const [
                                    DropdownMenuItem(value: 'image', child: Text('Image')),
                                    DropdownMenuItem(value: 'video', child: Text('Video')),
                                  ],
                                  onChanged: (v) => setState(() => _boostMediaType = v ?? 'image'),
                                ),
                                const SizedBox(height: 8),
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    final res = await FilePicker.pickFiles(
                                      type: FileType.custom,
                                      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'mp4', 'webm'],
                                    );
                                    final path = res.isEmpty ? null : res.first.path;
                                    if (path != null && mounted) {
                                      setState(() => _boostFilePath = path);
                                    }
                                  },
                                  icon: const Icon(Icons.upload_file_rounded),
                                  label: Text(_boostFilePath != null ? p.basename(_boostFilePath!) : 'Pilih File Media Iklan'),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _boostUrlCtrl,
                                  decoration: const InputDecoration(labelText: 'Atau URL Media (jika tidak pilih file)'),
                                ),
                                const SizedBox(height: 10),
                                FilledButton.icon(
                                  onPressed: () async {
                                    if (_boostTitleCtrl.text.trim().isEmpty) return;
                                    final err = await _api.submitBoostAd(
                                      title: _boostTitleCtrl.text,
                                      description: _boostDescCtrl.text,
                                      mediaType: _boostMediaType,
                                      mediaFilePath: _boostFilePath,
                                      mediaUrl: _boostUrlCtrl.text,
                                    );
                                    if (!mounted) return;
                                    if (err != null) {
                                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(err)));
                                    } else {
                                      _boostTitleCtrl.clear();
                                      _boostDescCtrl.clear();
                                      _boostUrlCtrl.clear();
                                      setState(() => _boostFilePath = null);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Pengajuan Boost Toko dikirim ke Admin!')),
                                      );
                                      await _load();
                                    }
                                  },
                                  icon: const Icon(Icons.campaign_rounded),
                                  label: const Text('Ajukan Boost Toko'),
                                ),
                                const SizedBox(height: 10),
                                for (final b in _boostAds)
                                  ListTile(
                                    dense: true,
                                    title: Text(b['title']?.toString() ?? ''),
                                    subtitle: Text('Status: ${b['approval_status'] ?? 'pending'} • Tayang: ${b['impressions_count'] ?? 0} • Klik: ${b['clicks_count'] ?? 0}'),
                                  ),
                              ],
                            ),

                            // Tab 6: Analisa Toko & CRM Konsumen
                            ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _StatChip('Dilihat', '${_analytics['views_count'] ?? 0}'),
                                    _StatChip('Konsumen', '${_analytics['customers_count'] ?? 0}'),
                                    _StatChip('Order', '${_analytics['orders_count'] ?? 0}'),
                                    _StatChip('Booking', '${_analytics['bookings_count'] ?? 0}'),
                                    _StatChip('Rating', '${_analytics['rating_avg'] ?? 0} ★ (${_analytics['rating_count'] ?? 0})'),
                                  ],
                                ),
                                const SizedBox(height: 16),
                                const Text('Produk Paling Banyak Dilihat',
                                    style: TextStyle(fontWeight: FontWeight.w800)),
                                const SizedBox(height: 6),
                                for (final tp in (_analytics['top_products'] as List<dynamic>? ?? const []))
                                  ListTile(
                                    dense: true,
                                    title: Text((tp as Map)['name']?.toString() ?? ''),
                                    trailing: Text('${tp['views_count'] ?? 0} views'),
                                  ),
                                const Divider(),
                                const Text('Database Konsumen (Nama & WhatsApp)',
                                    style: TextStyle(fontWeight: FontWeight.w800)),
                                for (final c in _customers)
                                  ListTile(
                                    dense: true,
                                    title: Text(c['name']?.toString() ?? ''),
                                    subtitle: Text(c['whatsapp']?.toString() ?? ''),
                                    trailing: Text('${c['orders_count'] ?? 1}x order'),
                                  ),
                              ],
                            ),

      // Tab 7: Chat Pembeli (2-Way Store Owner <-> Registered Buyer)
      _buildOwnerBuyerChatsTab(),
    ];

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.bg(context),
        title: const Row(
          children: [
            Icon(Icons.storefront_rounded, color: AppColors.spotifyGreen),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                'Pengaturan Toko, QR & Antrean POS',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat Ulang Data Toko',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.spotifyGreen,
                foregroundColor: Colors.white,
              ),
              onPressed: _saving ? null : _saveAndSyncPosProducts,
              icon: const Icon(Icons.save_rounded, size: 17),
              label: Text(_saving ? 'Menyimpan...' : 'Simpan'),
            ),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : isWide
                  ? Row(
                      children: [
                        NavigationRail(
                          selectedIndex: _selectedSectionIdx,
                          onDestinationSelected: (idx) =>
                              setState(() => _selectedSectionIdx = idx),
                          extended: MediaQuery.sizeOf(context).width >= 1120,
                          destinations: [
                            const NavigationRailDestination(
                              icon: Icon(Icons.tune_rounded),
                              label: Text('Pengaturan Toko'),
                            ),
                            const NavigationRailDestination(
                              icon: Icon(Icons.qr_code_2_rounded),
                              label: Text('QR Menu & Maps'),
                            ),
                            NavigationRailDestination(
                              icon: Badge(
                                isLabelVisible:
                                    _orders.isNotEmpty || pendingCallsCount > 0,
                                label: Text(
                                  '${_orders.length + pendingCallsCount}',
                                ),
                                child: const Icon(Icons.receipt_long_rounded),
                              ),
                              label: const Text('Antrean Order'),
                            ),
                            const NavigationRailDestination(
                              icon: Icon(Icons.music_note_rounded),
                              label: Text('Voucher & Jukebox'),
                            ),
                            const NavigationRailDestination(
                              icon: Icon(Icons.campaign_rounded),
                              label: Text('Keuangan & Boost'),
                            ),
                            const NavigationRailDestination(
                              icon: Icon(Icons.analytics_rounded),
                              label: Text('Analisa & CRM'),
                            ),
                            NavigationRailDestination(
                              icon: Badge(
                                isLabelVisible: _buyerChats.isNotEmpty,
                                label: Text('${_buyerChats.length}'),
                                child: const Icon(Icons.chat_rounded),
                              ),
                              label: const Text('Chat Pembeli'),
                            ),
                          ],
                        ),
                        const VerticalDivider(width: 1),
                        Expanded(
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 960),
                              child: pages[_selectedSectionIdx],
                            ),
                          ),
                        ),
                      ],
                    )
                  : DefaultTabController(
                      length: 7,
                      child: Column(
                        children: [
                          TabBar(
                            isScrollable: true,
                            tabs: [
                              const Tab(text: 'Pengaturan Toko'),
                              const Tab(text: 'QR Menu & Maps'),
                              Tab(
                                text:
                                    'Antrean (${_orders.length + pendingCallsCount})',
                              ),
                              const Tab(text: 'Voucher & Jukebox'),
                              const Tab(text: 'Keuangan & Boost'),
                              const Tab(text: 'Analisa & CRM'),
                              Tab(text: 'Chat Pembeli (${_buyerChats.length})'),
                            ],
                          ),
                          Expanded(child: TabBarView(children: pages)),
                        ],
                      ),
                    ),
    );
  }

  Widget _buildOwnerBuyerChatsTab() {
    if (_buyerChats.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.chat_bubble_outline_rounded, size: 42),
              const SizedBox(height: 10),
              const Text(
                'Belum ada pesan dari pembeli.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 10),
              OutlinedButton.icon(
                onPressed: _load,
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: const Text('Muat Ulang'),
              ),
            ],
          ),
        ),
      );
    }

    final selected = _selectedBuyerId != null
        ? _buyerChats.cast<Map<String, dynamic>?>().firstWhere(
              (c) => c?['customer_user_id'] == _selectedBuyerId,
              orElse: () => null,
            )
        : null;

    if (selected == null) {
      return ListView.separated(
        padding: const EdgeInsets.all(14),
        itemCount: _buyerChats.length,
        separatorBuilder: (_, _) => const SizedBox(height: 8),
        itemBuilder: (_, i) {
          final thread = _buyerChats[i];
          final custId = (thread['customer_user_id'] as num?)?.toInt() ?? 0;
          final unread = (thread['unread_count'] as num?)?.toInt() ?? 0;
          return Card(
            child: ListTile(
              leading: const CircleAvatar(
                child: Icon(Icons.person_rounded),
              ),
              title: Text(thread['customer_name']?.toString() ?? 'Pembeli'),
              subtitle: Text(
                thread['last_message']?.toString() ?? '',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: unread > 0
                  ? Badge(label: Text('$unread'))
                  : const Icon(Icons.chevron_right_rounded),
              onTap: () => setState(() => _selectedBuyerId = custId),
            ),
          );
        },
      );
    }

    final custId = (selected['customer_user_id'] as num?)?.toInt() ?? 0;
    final msgs = (selected['messages'] as List?)
            ?.whereType<Map>()
            .map((m) => Map<String, dynamic>.from(m))
            .toList() ??
        const <Map<String, dynamic>>[];

    return Column(
      children: [
        ListTile(
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => setState(() => _selectedBuyerId = null),
          ),
          title: Text(selected['customer_name']?.toString() ?? 'Pembeli'),
          subtitle: selected['customer_phone'] != null
              ? Text('WA: ${selected['customer_phone']}')
              : null,
          trailing: IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _load,
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(14),
            itemCount: msgs.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (_, idx) {
              final m = msgs[idx];
              final isOwner = m['sender_type'] == 'owner';
              return Align(
                alignment:
                    isOwner ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: const BoxConstraints(maxWidth: 300),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isOwner
                        ? const Color(0xFF22C55E).withValues(alpha: 0.16)
                        : const Color(0xFF0EA5E9).withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isOwner
                            ? 'Anda (Toko)'
                            : (selected['customer_name']?.toString() ??
                                'Pembeli'),
                        style: const TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(m['body']?.toString() ?? ''),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _ownerChatReplyCtrl,
                  decoration: const InputDecoration(
                    hintText: 'Balas pesan pembeli...',
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: _sendingOwnerChat
                    ? null
                    : () async {
                        final txt = _ownerChatReplyCtrl.text.trim();
                        if (txt.isEmpty) return;
                        setState(() => _sendingOwnerChat = true);
                        final err =
                            await _api.replyOwnerStoreChat(custId, txt);
                        if (!mounted) return;
                        setState(() => _sendingOwnerChat = false);
                        if (err == null) {
                          _ownerChatReplyCtrl.clear();
                          await _load();
                        } else {
                          ScaffoldMessenger.of(context)
                              .showSnackBar(SnackBar(content: Text(err)));
                        }
                      },
                child: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatChip extends StatelessWidget {
  final String label;
  final String value;
  const _StatChip(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Chip(label: Text('$label: $value'));
  }
}

/// Public store detail + products + GPS + Coffeeshop table booking sheet.
Future<void> showStoreDetailSheet(
  BuildContext context,
  Map<String, dynamic> store,
) async {
  final slug = store['slug']?.toString() ?? '';
  if (slug.isNotEmpty) {
    unawaited(BackendApiService.instance.trackStoreView(slug));
  }
  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (ctx) {
      final products = (store['products'] as List<dynamic>? ?? const [])
          .whereType<Map<String, dynamic>>()
          .toList();
      final isCoffee = store['store_type'] == 'coffeeshop';
      final lat = store['latitude'];
      final lng = store['longitude'];

      return SizedBox(
        height: MediaQuery.of(ctx).size.height * 0.78,
        child: ListView(
          padding: const EdgeInsets.all(18),
          children: [
            Row(
              children: [
                const Icon(Icons.storefront_rounded, color: AppColors.spotifyGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    store['name']?.toString() ?? 'Toko',
                    style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900),
                  ),
                ),
                Chip(label: Text((store['store_type']?.toString() ?? 'umum').toUpperCase())),
              ],
            ),
            if (store['address'] != null && store['address'].toString().isNotEmpty) ...[
              const SizedBox(height: 6),
              Text('Alamat: ${store['address']}'),
            ],
            if (lat != null && lng != null) ...[
              const SizedBox(height: 4),
              Text('GPS: $lat, $lng', style: const TextStyle(fontSize: 12)),
            ],
            const SizedBox(height: 12),
            if (isCoffee)
              FilledButton.icon(
                onPressed: () => _showBookingDialog(ctx, store),
                icon: const Icon(Icons.table_restaurant_rounded),
                label: const Text('Booking Meja Coffeeshop (Khusus User Terdaftar)'),
              ),
            const SizedBox(height: 14),
            Text('Menu & Produk (${products.length})',
                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
            const SizedBox(height: 8),
            for (final p in products)
              Card(
                child: ListTile(
                  title: Text(p['name']?.toString() ?? ''),
                  subtitle: Text('Rp ${p['price'] ?? 0} / ${p['unit'] ?? 'pcs'}'),
                  onTap: () {
                    final pid = (p['id'] as num?)?.toInt();
                    if (slug.isNotEmpty && pid != null) {
                      unawaited(BackendApiService.instance.trackStoreView(slug, productId: pid));
                    }
                  },
                ),
              ),
          ],
        ),
      );
    },
  );
}

Future<void> _showBookingDialog(
  BuildContext context,
  Map<String, dynamic> store,
) async {
  final token = await BackendApiService.instance.getToken();
  if (!context.mounted) return;
  if (token == null || token.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Hanya user yang sudah register & login yang bisa booking meja.'),
      ),
    );
    return;
  }
  final waCtrl = TextEditingController();
  final notesCtrl = TextEditingController();
  String tableNum = 'Meja 1';
  int guests = 2;

  await showDialog<void>(
    context: context,
    builder: (dlgCtx) => StatefulBuilder(
      builder: (dlgCtx, setDlg) => AlertDialog(
        title: Text('Booking Meja • ${store['name']}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              initialValue: tableNum,
              items: [
                for (int i = 1; i <= ((store['tables_count'] as num?)?.toInt() ?? 10).clamp(1, 50); i++)
                  DropdownMenuItem(value: 'Meja $i', child: Text('Meja $i')),
              ],
              onChanged: (v) => setDlg(() => tableNum = v ?? 'Meja 1'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: waCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'No. WhatsApp Anda'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: notesCtrl,
              decoration: const InputDecoration(labelText: 'Catatan (opsional)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dlgCtx), child: const Text('Batal')),
          FilledButton(
            onPressed: () async {
              final err = await BackendApiService.instance.bookCoffeeshopTable(
                slug: store['slug']?.toString() ?? '',
                tableNumber: tableNum,
                guestsCount: guests,
                bookingTime: DateTime.now().add(const Duration(hours: 2)),
                customerWhatsapp: waCtrl.text,
                notes: notesCtrl.text,
              );
              if (dlgCtx.mounted) Navigator.pop(dlgCtx);
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(err ?? 'Booking $tableNum berhasil dikirim!')),
                );
              }
            },
            child: const Text('Booking Sekarang'),
          ),
        ],
      ),
    ),
  );
  waCtrl.dispose();
  notesCtrl.dispose();
}

/// Disguised Native Ad Card (Image or Video) blended between home cards.
class NativeAdCard extends StatefulWidget {
  final Map<String, dynamic> ad;
  const NativeAdCard({super.key, required this.ad});

  @override
  State<NativeAdCard> createState() => _NativeAdCardState();
}

class _NativeAdCardState extends State<NativeAdCard> {
  mk.Player? _thumbPlayer;
  mkv.VideoController? _thumbController;
  StreamSubscription<int?>? _thumbWidthSub;
  bool _thumbReady = false;

  @override
  void initState() {
    super.initState();
    final mediaType = widget.ad['media_type']?.toString() ?? 'image';
    final url = widget.ad['media_url']?.toString() ?? '';
    final thumbUrl = widget.ad['thumbnail_url']?.toString() ?? '';
    if (mediaType == 'video' &&
        !thumbUrl.startsWith('http') &&
        url.startsWith('http') &&
        MusicProvider.isMediaKitInitialized) {
      _initVideoThumbnail(url);
    }
  }

  Future<void> _initVideoThumbnail(String url) async {
    try {
      final player = mk.Player(
        configuration: const mk.PlayerConfiguration(title: 'Ad Thumbnail'),
      );
      final controller = mkv.VideoController(player);
      _thumbPlayer = player;
      _thumbController = controller;
      await player.setVolume(0);
      if (!mounted) return;
      _thumbWidthSub = player.stream.width.listen((w) {
        if ((w ?? 0) > 0 && mounted && !_thumbReady) {
          setState(() => _thumbReady = true);
        }
      });
      await player.open(mk.Media(url), play: false);
    } catch (_) {
      // Fallback to poster placeholder if native player is unavailable.
    }
  }

  @override
  void dispose() {
    unawaited(_thumbWidthSub?.cancel());
    unawaited(_thumbPlayer?.dispose());
    super.dispose();
  }

  void _handleAdTap(int adId, String mediaType, String mediaUrl) {
    if (adId > 0) {
      unawaited(BackendApiService.instance.trackAdClick(adId));
    }
    if (mediaType == 'video' && mediaUrl.isNotEmpty) {
      showDialog<void>(
        context: context,
        barrierDismissible: true,
        builder: (_) => _VideoAdPopupDialog(ad: widget.ad),
      );
    }
  }

  Widget _buildVideoThumbnail(
    BuildContext context,
    String mediaUrl,
    String thumbUrl,
  ) {
    Widget basePreview;
    if (thumbUrl.startsWith('http')) {
      basePreview = Image.network(
        thumbUrl,
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.contain,
        errorBuilder: (_, _, _) => _buildVideoPosterFallback(context),
      );
    } else if (_thumbReady && _thumbController != null) {
      basePreview = mkv.Video(
        controller: _thumbController!,
        controls: mkv.NoVideoControls,
        fit: BoxFit.contain,
      );
    } else {
      basePreview = _buildVideoPosterFallback(context);
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        Positioned.fill(child: basePreview),
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.65),
            shape: BoxShape.circle,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.85),
              width: 1.5,
            ),
          ),
          child: const Icon(
            Icons.play_arrow_rounded,
            color: Colors.white,
            size: 30,
          ),
        ),
        Positioned(
          top: 8,
          left: 8,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: Colors.black.withValues(alpha: 0.72),
              borderRadius: BorderRadius.circular(999),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.videocam_rounded, color: Colors.white, size: 12),
                SizedBox(width: 4),
                Text(
                  'VIDEO',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildVideoPosterFallback(BuildContext context) {
    return Container(
      width: double.infinity,
      height: 150,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.elevated(context),
            AppColors.card(context),
          ],
        ),
      ),
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: Text(
            'Ketuk untuk putar video iklan',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: AppColors.subtext(context),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.ad['title']?.toString() ?? '';
    final desc = widget.ad['description']?.toString() ?? '';
    final mediaUrl = widget.ad['media_url']?.toString() ?? '';
    final thumbUrl = widget.ad['thumbnail_url']?.toString() ?? '';
    final mediaType = widget.ad['media_type']?.toString() ?? 'image';
    final adId = (widget.ad['id'] as num?)?.toInt() ?? 0;

    return GestureDetector(
      onTap: () => _handleAdTap(adId, mediaType, mediaUrl),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.highlight(context)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Container(
                width: double.infinity,
                constraints: const BoxConstraints(minHeight: 110, maxHeight: 220),
                color: AppColors.elevated(context),
                child: mediaType == 'video'
                    ? _buildVideoThumbnail(context, mediaUrl, thumbUrl)
                    : Image.network(
                        mediaUrl,
                        width: double.infinity,
                        height: double.infinity,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => const SizedBox(
                          height: 120,
                          child: Center(child: Icon(Icons.campaign_rounded)),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5),
                  ),
                  if (desc.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      desc,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, color: AppColors.subtext(context)),
                    ),
                  ],
                  const SizedBox(height: 4),
                  Text(
                    'Disponsori',
                    style: TextStyle(fontSize: 10, color: AppColors.subtext(context)),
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

class _VideoAdPopupDialog extends StatefulWidget {
  final Map<String, dynamic> ad;

  const _VideoAdPopupDialog({required this.ad});

  @override
  State<_VideoAdPopupDialog> createState() => _VideoAdPopupDialogState();
}

class _VideoAdPopupDialogState extends State<_VideoAdPopupDialog> {
  mk.Player? _player;
  mkv.VideoController? _controller;
  StreamSubscription<String>? _errorSub;
  StreamSubscription<int?>? _widthSub;
  bool _isReady = false;
  String? _errorMsg;

  @override
  void initState() {
    super.initState();
    _startPlayback();
  }

  Future<void> _startPlayback() async {
    final url = widget.ad['media_url']?.toString() ?? '';
    if (!url.startsWith('http')) {
      setState(() => _errorMsg = 'URL video iklan tidak valid.');
      return;
    }
    if (!MusicProvider.isMediaKitInitialized) {
      setState(() => _errorMsg = 'Pemutar video belum siap di perangkat ini.');
      return;
    }
    setState(() {
      _isReady = false;
      _errorMsg = null;
    });
    try {
      await _errorSub?.cancel();
      await _widthSub?.cancel();
      await _player?.dispose();
      if (!mounted) return;

      final player = mk.Player(
        configuration: const mk.PlayerConfiguration(title: 'Video Iklan'),
      );
      final controller = mkv.VideoController(player);
      _player = player;
      _controller = controller;

      _widthSub = player.stream.width.listen((w) {
        if ((w ?? 0) > 0 && mounted && !_isReady) {
          setState(() => _isReady = true);
        }
      });
      _errorSub = player.stream.error.listen((err) {
        if (err.isNotEmpty && mounted) {
          setState(() => _errorMsg = err);
        }
      });

      await player.setPlaylistMode(mk.PlaylistMode.single);
      await player.open(mk.Media(url), play: true);
    } catch (e) {
      if (mounted) {
        setState(() => _errorMsg = 'Gagal memutar video: $e');
      }
    }
  }

  @override
  void dispose() {
    unawaited(_errorSub?.cancel());
    unawaited(_widthSub?.cancel());
    unawaited(_player?.dispose());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final title = widget.ad['title']?.toString() ?? 'Iklan Video';
    final desc = widget.ad['description']?.toString() ?? '';

    return Dialog(
      backgroundColor: AppColors.card(context),
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      clipBehavior: Clip.antiAlias,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 720),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.spotifyGreen.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: const Text(
                      'Disponsori',
                      style: TextStyle(
                        fontSize: 10.5,
                        fontWeight: FontWeight.w700,
                        color: AppColors.spotifyGreen,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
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
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Container(
                color: Colors.black,
                child: _errorMsg != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                color: Colors.white70,
                                size: 36,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                _errorMsg!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12.5,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: _startPlayback,
                                icon: const Icon(Icons.refresh_rounded, size: 18),
                                label: const Text('Coba Lagi'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_controller != null)
                            mkv.Video(
                              controller: _controller!,
                              controls: mkv.AdaptiveVideoControls,
                              fit: BoxFit.contain,
                            ),
                          if (!_isReady)
                            const CircularProgressIndicator(color: Colors.white),
                        ],
                      ),
              ),
            ),
            if (desc.isNotEmpty)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                child: Text(
                  desc,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.subtext(context),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Fetches and renders active approved ads strictly for a single [placement].
class PlacementAdBanner extends StatefulWidget {
  final String placement;
  final EdgeInsetsGeometry padding;

  const PlacementAdBanner({
    super.key,
    required this.placement,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 8),
  });

  @override
  State<PlacementAdBanner> createState() => _PlacementAdBannerState();
}

class _PlacementAdBannerState extends State<PlacementAdBanner> {
  List<Map<String, dynamic>> _ads = const [];

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    final list = await BackendApiService.instance.fetchNativeAds(
      placement: widget.placement,
    );
    if (!mounted) return;
    setState(() => _ads = list);
  }

  @override
  Widget build(BuildContext context) {
    if (_ads.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: widget.padding,
      child: SizedBox(
        height: 236,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: _ads.length,
          separatorBuilder: (_, _) => const SizedBox(width: 12),
          itemBuilder: (_, idx) => SizedBox(
            width: 300,
            child: NativeAdCard(ad: _ads[idx]),
          ),
        ),
      ),
    );
  }
}
