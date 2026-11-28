import 'package:flutter/material.dart';

import '../services/backend_api_service.dart';
import '../theme/app_theme.dart';
import 'store_profile_screen.dart';

class AllStoresScreen extends StatefulWidget {
  const AllStoresScreen({super.key});

  static Future<void> show(BuildContext context) async {
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(
        builder: (_) => const AllStoresScreen(),
      ),
    );
  }

  @override
  State<AllStoresScreen> createState() => _AllStoresScreenState();
}

class _AllStoresScreenState extends State<AllStoresScreen> {
  final TextEditingController _searchCtrl = TextEditingController();
  bool _loading = true;
  String _filterType = '';
  bool _onlyOpen = false;
  List<Map<String, dynamic>> _stores = const [];

  @override
  void initState() {
    super.initState();
    _loadStores();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadStores() async {
    setState(() => _loading = true);
    final list = await BackendApiService.instance.fetchDiscoverStores(
      storeType: _filterType.isEmpty ? null : _filterType,
      onlyOpen: _onlyOpen,
    );
    if (!mounted) return;
    setState(() {
      _stores = list;
      _loading = false;
    });
  }

  List<Map<String, dynamic>> get _filteredStores {
    final q = _searchCtrl.text.trim().toLowerCase();
    if (q.isEmpty) return _stores;
    return _stores.where((s) {
      final name = (s['name'] ?? '').toString().toLowerCase();
      final addr = (s['address'] ?? '').toString().toLowerCase();
      final type = (s['store_type'] ?? '').toString().toLowerCase();
      final prods = (s['products'] as List<dynamic>? ?? const [])
          .whereType<Map>()
          .map((p) => (p['name'] ?? '').toString().toLowerCase())
          .join(' ');
      return name.contains(q) ||
          addr.contains(q) ||
          type.contains(q) ||
          prods.contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final textColor = AppColors.text(context);
    final subtextColor = AppColors.subtext(context);
    final cardColor = AppColors.card(context);
    final borderColor = AppColors.highlight(context);
    final stores = _filteredStores;

    return Scaffold(
      backgroundColor: AppColors.bg(context),
      appBar: AppBar(
        backgroundColor: AppColors.bg(context),
        foregroundColor: textColor,
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Semua Toko',
              style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18),
            ),
            Text(
              'Jelajahi semua toko, cafe, rental & homestay',
              style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w500),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadStores,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              controller: _searchCtrl,
              style: TextStyle(color: textColor),
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                hintText: 'Cari nama toko, alamat, atau produk...',
                hintStyle: TextStyle(color: subtextColor, fontSize: 13.5),
                prefixIcon: Icon(Icons.search_rounded, color: subtextColor),
                suffixIcon: _searchCtrl.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded, size: 18),
                        onPressed: () {
                          _searchCtrl.clear();
                          setState(() {});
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
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              children: [
                for (final f in const [
                  ('', 'Semua'),
                  ('coffeeshop', 'Coffeeshop'),
                  ('resto', 'Resto'),
                  ('rental_kendaraan', 'Rental'),
                  ('homestay', 'Homestay'),
                  ('retail', 'Retail'),
                  ('jasa', 'Jasa'),
                ]) ...[
                  ChoiceChip(
                    label: Text(f.$2),
                    selected: _filterType == f.$1 && !_onlyOpen,
                    onSelected: (_) {
                      setState(() {
                        _filterType = f.$1;
                        _onlyOpen = false;
                      });
                      _loadStores();
                    },
                  ),
                  const SizedBox(width: 8),
                ],
                FilterChip(
                  label: const Text('Buka Sekarang'),
                  selected: _onlyOpen,
                  onSelected: (sel) {
                    setState(() => _onlyOpen = sel);
                    _loadStores();
                  },
                ),
              ],
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : stores.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.storefront_outlined,
                                size: 48,
                                color: subtextColor,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Belum ada toko yang cocok.',
                                style: TextStyle(
                                  color: textColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadStores,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final w = constraints.maxWidth;
                            final cols = w >= 1000 ? 3 : (w >= 640 ? 2 : 1);
                            return GridView.builder(
                              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                              itemCount: stores.length,
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: cols,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                mainAxisExtent: 196,
                              ),
                              itemBuilder: (_, idx) {
                                final s = stores[idx];
                                final name = s['name']?.toString() ?? 'Toko';
                                final addr = s['address']?.toString() ?? '';
                                final type = (s['store_type']?.toString() ?? 'umum')
                                    .replaceAll('_', ' ')
                                    .toUpperCase();
                                final isOpen = s['is_open'] != false;
                                final prods =
                                    (s['products'] as List<dynamic>? ?? const [])
                                        .whereType<Map>()
                                        .toList();
                                final ratingCount =
                                    (s['rating_count'] as num?)?.toInt() ?? 0;

                                return InkWell(
                                  onTap: () => StoreProfileScreen.show(context, s),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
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
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 3,
                                              ),
                                              decoration: BoxDecoration(
                                                color: AppColors.spotifyGreen
                                                    .withValues(alpha: 0.16),
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                type,
                                                style: const TextStyle(
                                                  color: AppColors.spotifyGreen,
                                                  fontSize: 10,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                            ),
                                            const Spacer(),
                                            if (ratingCount > 0) ...[
                                              Text(
                                                '★ ${s['rating_avg']}',
                                                style: const TextStyle(
                                                  color: Color(0xFFF59E0B),
                                                  fontSize: 11.5,
                                                  fontWeight: FontWeight.w800,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                            ],
                                            Text(
                                              isOpen ? 'BUKA' : 'TUTUP',
                                              style: TextStyle(
                                                color: isOpen
                                                    ? const Color(0xFF22C55E)
                                                    : Colors.redAccent,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        Text(
                                          name,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w900,
                                          ),
                                        ),
                                        if (addr.isNotEmpty) ...[
                                          const SizedBox(height: 3),
                                          Text(
                                            addr,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color: subtextColor,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ],
                                        const Spacer(),
                                        Row(
                                          children: [
                                            Text(
                                              '${prods.length} produk',
                                              style: TextStyle(
                                                color: subtextColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            const Spacer(),
                                            const Text(
                                              'Lihat Toko →',
                                              style: TextStyle(
                                                color: Color(0xFF38BDF8),
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ],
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
          ),
        ],
      ),
    );
  }
}
