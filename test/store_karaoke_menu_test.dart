import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musik_m3u_player/screens/store_profile_screen.dart';
import 'package:musik_m3u_player/theme/app_theme.dart';

void main() {
  test('isKaraokeMenuSupportedStore allows only resto and coffeeshop', () {
    expect(isKaraokeMenuSupportedStore('resto'), isTrue);
    expect(isKaraokeMenuSupportedStore('coffeeshop'), isTrue);
    expect(isKaraokeMenuSupportedStore('RESTO'), isTrue);
    expect(isKaraokeMenuSupportedStore('jasa'), isFalse);
    expect(isKaraokeMenuSupportedStore('rental_kendaraan'), isFalse);
    expect(isKaraokeMenuSupportedStore('homestay'), isFalse);
    expect(isKaraokeMenuSupportedStore('retail'), isFalse);
    expect(isKaraokeMenuSupportedStore('umum'), isFalse);
  });

  testWidgets('StoreProfileScreen shows Karaoke card for coffeeshop/resto only', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: StoreProfileScreen(
          key: ValueKey('store-1'),
          initialStore: {
            'id': 1,
            'name': 'Kopi Senja',
            'slug': 'kopi-senja',
            'store_type': 'coffeeshop',
            'is_open': true,
            'now_playing_title': 'Hati-Hati di Jalan',
            'now_playing_artist': 'Tulus',
            'products': [],
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Karaoke Lagu Toko'), findsOneWidget);
    expect(find.text('Hati-Hati di Jalan — Tulus'), findsOneWidget);
    expect(find.text('Karaoke'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: StoreProfileScreen(
          key: ValueKey('store-2'),
          initialStore: {
            'id': 2,
            'name': 'Bengkel Maju',
            'slug': 'bengkel-maju',
            'store_type': 'jasa',
            'is_open': true,
            'now_playing_title': 'Lagu Apa Saja',
            'now_playing_artist': 'Artis',
            'products': [],
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Karaoke Lagu Toko'), findsNothing);
    expect(find.text('Karaoke'), findsNothing);
  });

  testWidgets('AppColors semantic helpers resolve cleanly in light and dark themes', (tester) async {
    late Color lightSuccess;
    late Color darkSuccess;
    late Color lightBorder;
    late Color darkBorder;
    late Color lightInfo;
    late Color darkInfo;

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('light-theme-app'),
        theme: AppTheme.darkTheme,
        home: Builder(
          builder: (ctx) {
            lightSuccess = AppColors.successColor(ctx);
            lightBorder = AppColors.border(ctx);
            lightInfo = AppColors.infoColor(ctx);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(lightSuccess, AppColors.success);
    expect(lightBorder, Colors.black.withValues(alpha: 0.07));
    expect(lightInfo, AppColors.neonCyan);

    await tester.pumpWidget(
      MaterialApp(
        key: const ValueKey('dark-theme-app'),
        theme: AppTheme.trueDarkTheme,
        home: Builder(
          builder: (ctx) {
            darkSuccess = AppColors.successColor(ctx);
            darkBorder = AppColors.border(ctx);
            darkInfo = AppColors.infoColor(ctx);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(darkSuccess, AppColors.darkSuccess);
    expect(darkBorder, Colors.white.withValues(alpha: 0.08));
    expect(darkInfo, AppColors.darkInfo);
  });

  testWidgets('StoreProfileScreen renders header, search, category filter, and cart flow in dark theme without overflow', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.trueDarkTheme,
        home: const StoreProfileScreen(
          key: ValueKey('resto-cart-test'),
          initialStore: {
            'id': 10,
            'name': 'Warung Harmoni',
            'slug': 'warung-harmoni',
            'store_type': 'resto',
            'is_open': true,
            'rating_avg': 4.8,
            'rating_count': 24,
            'address': 'Jl. Pemuda No. 12',
            'opening_hours': '09:00 - 22:00',
            'available_tables_count': 5,
            'has_power_outlets': true,
            'now_playing_title': '',
            'products': [
              {
                'id': 101,
                'name': 'Kopi Susu Gula Aren',
                'category': 'Minuman',
                'price': 22000,
                'unit': 'cup',
                'stock': 15,
              },
              {
                'id': 102,
                'name': 'Nasi Goreng Kampung',
                'category': 'Makanan',
                'price': 28000,
                'unit': 'porsi',
                'stock': 8,
              },
            ],
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('BUKA'), findsOneWidget);
    expect(find.text('Karaoke Lagu Toko'), findsOneWidget);
    expect(find.text('Sisa 5 Meja Kosong'), findsOneWidget);
    expect(find.text('Colokan Tersedia'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Kopi Susu Gula Aren'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Menu & Produk'), findsOneWidget);

    // Filter by category
    await tester.ensureVisible(find.text('Minuman'));
    await tester.tap(find.text('Minuman'));
    await tester.pump();
    expect(find.text('Kopi Susu Gula Aren'), findsOneWidget);
    expect(find.text('Nasi Goreng Kampung'), findsNothing);

    // Reset filter and add item to cart
    await tester.ensureVisible(find.text('Semua'));
    await tester.tap(find.text('Semua'));
    await tester.pump();
    await tester.scrollUntilVisible(
      find.text('+ Beli').first,
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('+ Beli').first);
    await tester.pump();

    expect(find.text('Keranjang (1 item)'), findsOneWidget);
    expect(find.text('Rp 22000'), findsOneWidget);
    expect(find.text('Checkout'), findsOneWidget);
  });

  testWidgets('StoreProfileScreen hides Karaoke for rental/homestay and shows specialized CTA labels on wide viewport', (tester) async {
    tester.view.physicalSize = const Size(1100, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const StoreProfileScreen(
          key: ValueKey('rental-test'),
          initialStore: {
            'id': 20,
            'name': 'Rental Nusantara',
            'slug': 'rental-nusantara',
            'store_type': 'rental_kendaraan',
            'is_open': true,
            'products': [
              {
                'id': 201,
                'name': 'Avanza Veloz',
                'category': 'MPV',
                'price': 350000,
                'unit': 'hari',
                'stock': 3,
                'attributes': {
                  'vehicle_type': 'MPV',
                  'transmission': 'Automatic',
                  'seats': 7,
                  'with_driver': false,
                },
              },
            ],
          },
        ),
      ),
    );
    await tester.pump();

    expect(find.text('Karaoke Lagu Toko'), findsNothing);
    expect(find.text('+ Sewa'), findsOneWidget);
    expect(find.text('MPV • Automatic • 7 Kursi • Lepas Kunci'), findsOneWidget);
  });

  testWidgets('Info Wi-Fi dialog opens cleanly on 390x844 and 640x360 without LayoutBuilder intrinsic crash', (tester) async {
    for (final size in const [Size(390, 844), Size(640, 360)]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey('wifi-${size.width}x${size.height}'),
          theme: AppTheme.darkTheme,
          home: const StoreProfileScreen(
            initialStore: {
              'id': 30,
              'name': 'Kafe Teduh',
              'slug': 'kafe-teduh',
              'store_type': 'coffeeshop',
              'is_open': true,
              'enable_wifi_info': true,
              'wifi_ssid': 'KafeTeduh_5G',
              'wifi_password': 'kopienak123',
              'products': [],
            },
          ),
        ),
      );
      await tester.pump();

      await tester.ensureVisible(find.text('Info Wi-Fi'));
      await tester.tap(find.text('Info Wi-Fi'));
      await tester.pump();

      expect(find.text('Wi-Fi Pengunjung'), findsOneWidget);
      expect(find.text('Nama Wi-Fi (SSID): KafeTeduh_5G'), findsOneWidget);
      expect(find.text('Password: kopienak123'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.ensureVisible(find.text('Tutup'));
      await tester.pump();
      await tester.tap(find.text('Tutup'));
      await tester.pump();
    }
    tester.view.reset();
  });

  testWidgets('Panggil Pelayan and Lacak Pesanan dialogs fit without overflow including 320x568 with textScale 1.3 and keyboard viewInsets', (tester) async {
    addTearDown(tester.view.reset);

    for (final cfg in const [
      (size: Size(390, 844), bottomInset: 0.0, textScale: 1.0),
      (size: Size(375, 667), bottomInset: 300.0, textScale: 1.0),
      (size: Size(320, 568), bottomInset: 300.0, textScale: 1.3),
    ]) {
      tester.view.physicalSize = cfg.size;
      tester.view.devicePixelRatio = 1.0;
      tester.view.viewInsets = FakeViewPadding(bottom: cfg.bottomInset);

      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey('waiter-${cfg.size.width}-${cfg.bottomInset}-${cfg.textScale}'),
          theme: AppTheme.trueDarkTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(cfg.textScale),
            ),
            child: child!,
          ),
          home: const StoreProfileScreen(
            initialStore: {
              'id': 31,
              'name': 'Resto Nusantara',
              'slug': 'resto-nusantara',
              'store_type': 'resto',
              'is_open': true,
              'enable_order_tracking': true,
              'enable_waiter_call': true,
              'products': [],
            },
          ),
        ),
      );
      await tester.pump();

      await Scrollable.ensureVisible(
        tester.element(find.text('Panggil Pelayan')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Panggil Pelayan'));
      await tester.pump();

      expect(find.text('Panggil Pelayan / Minta Bill'), findsOneWidget);
      expect(find.text('Keperluan'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Batal'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));

      await Scrollable.ensureVisible(
        tester.element(find.text('Lacak Pesanan')),
        alignment: 0.5,
      );
      await tester.pump();
      await tester.tap(find.text('Lacak Pesanan'));
      await tester.pump();

      expect(find.text('Lacak Status Pesanan'), findsOneWidget);
      expect(find.text('Kode Pesanan (ORD-...)'), findsOneWidget);
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Tutup'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
    }
  });

  testWidgets('Lihat Peta (Maps) dialog fits landscape 640x360 without overflow', (tester) async {
    tester.view.physicalSize = const Size(640, 360);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const StoreProfileScreen(
          initialStore: {
            'id': 32,
            'name': 'Kedai Peta',
            'slug': 'kedai-peta',
            'store_type': 'coffeeshop',
            'is_open': true,
            'address': 'Jl. Merdeka No. 10, Bandung',
            'latitude': -6.9175,
            'longitude': 107.6191,
            'products': [],
          },
        ),
      ),
    );
    await tester.pump();

    await tester.ensureVisible(find.text('Lihat Peta (Maps)'));
    await tester.tap(find.text('Lihat Peta (Maps)'));
    await tester.pump();

    expect(find.text('Lokasi Kedai Peta'), findsOneWidget);
    expect(find.text('GPS: -6.917500, 107.619100'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('StoreProfileScreen handles 320x568, 372x812 & 375x812 at textScale 1.3 with qty=100 and empty category without overflow', (tester) async {
    addTearDown(tester.view.reset);

    for (final size in const [
      Size(320, 568),
      Size(372, 812),
      Size(375, 812),
    ]) {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1.0;

      await tester.pumpWidget(
        MaterialApp(
          key: ValueKey('narrow-${size.width}'),
          theme: AppTheme.darkTheme,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: const TextScaler.linear(1.3),
            ),
            child: child!,
          ),
          home: const StoreProfileScreen(
            initialStore: {
              'id': 33,
              'name': 'Warung Sempit',
              'slug': 'warung-sempit',
              'store_type': 'coffeeshop',
              'is_open': true,
              'enable_order_tracking': true,
              'enable_waiter_call': true,
              'enable_wifi_info': true,
              'wifi_ssid': 'WarungWiFi',
              'enable_jukebox_queue': true,
              'latitude': -6.2,
              'longitude': 106.8,
              'products': [
                {
                  'id': 301,
                  'name': 'Es Kopi Susu',
                  'category': '',
                  'price': 18000,
                  'unit': 'cup',
                  'stock': 120,
                },
                {
                  'id': 302,
                  'name': 'Matcha Latte',
                  'category': 'Non-Kopi',
                  'price': 24000,
                  'unit': 'cup',
                  'stock': 50,
                },
              ],
            },
          ),
        ),
      );
      await tester.pump();

      await tester.scrollUntilVisible(
        find.text('Es Kopi Susu'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('UMUM'), findsOneWidget);
      expect(find.text('Menu & Produk'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('+ Beli').first,
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.ensureVisible(find.text('+ Beli').first);
      await tester.pump();
      await tester.tap(find.text('+ Beli').first);
      await tester.pump();

      final addBtn = find.byIcon(Icons.add_rounded).first;
      for (var i = 1; i < 100; i++) {
        await tester.tap(addBtn);
      }
      await tester.pump();

      expect(find.text('100'), findsOneWidget);
      final tanyaSize = tester.getSize(find.text('Tanya').first);
      expect(tanyaSize.height, lessThan(26.0));
      expect(tester.takeException(), isNull);
    }
  });

  test('AppTheme light and dark inputDecorationTheme contrast against dialog and bottomSheet surfaces', () {
    for (final theme in [AppTheme.darkTheme, AppTheme.trueDarkTheme]) {
      final input = theme.inputDecorationTheme;
      final dialogBg = theme.dialogTheme.backgroundColor;
      final sheetBg = theme.bottomSheetTheme.backgroundColor;

      expect(input.fillColor, isNot(equals(dialogBg)));
      expect(input.fillColor, isNot(equals(sheetBg)));
      expect(input.enabledBorder, isA<OutlineInputBorder>());
      final enabledSide = (input.enabledBorder! as OutlineInputBorder).borderSide;
      expect(enabledSide.style, isNot(BorderStyle.none));
      expect(enabledSide.width, greaterThan(0));
    }
  });

  testWidgets('Panggil Pelayan, Lacak Pesanan, and Jukebox handle enterText and stepped exit transition on 320x568 with textScale 1.5 and keyboard viewInsets', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300.0);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.trueDarkTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: const StoreProfileScreen(
          initialStore: {
            'id': 34,
            'name': 'Resto Uji',
            'slug': 'resto-uji',
            'store_type': 'resto',
            'is_open': true,
            'enable_order_tracking': true,
            'enable_waiter_call': true,
            'enable_jukebox_queue': true,
            'products': [],
          },
        ),
      ),
    );
    await tester.pump();

    // 1. Panggil Pelayan: enter text -> tap Batal -> stepped exit frames
    await Scrollable.ensureVisible(
      tester.element(find.text('Panggil Pelayan')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Panggil Pelayan'));
    await tester.pump();

    expect(find.text('Panggil Pelayan / Minta Bill'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Nomor Meja (wajib)'),
      'A12',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Catatan (Opsional)'),
      'Tambahkan es batu',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Batal'));
    await tester.pump();
    await tester.tap(find.text('Batal'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Panggil Pelayan / Minta Bill'), findsNothing);

    // 2. Lacak Pesanan: enter text -> tap Tutup -> stepped exit frames
    await Scrollable.ensureVisible(
      tester.element(find.text('Lacak Pesanan')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Lacak Pesanan'));
    await tester.pump();

    expect(find.text('Lacak Status Pesanan'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Kode Pesanan (ORD-...)'),
      'ORD-9988',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Tutup'));
    await tester.pump();
    await tester.tap(find.text('Tutup'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Lacak Status Pesanan'), findsNothing);

    // 3. Jukebox & Voting sheet: enter text -> pop -> stepped exit frames
    await Scrollable.ensureVisible(
      tester.element(find.text('Jukebox & Voting')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Jukebox & Voting'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Antrean Lagu Jukebox & Voting'), findsOneWidget);
    await tester.enterText(
      find.widgetWithText(TextField, 'Judul Lagu Request'),
      'Separuh Aku',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Artis (Opsional)'),
      'Noah',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'No. Meja'),
      'B4',
    );
    await tester.pump();
    expect(tester.takeException(), isNull);

    Navigator.of(tester.element(find.text('Antrean Lagu Jukebox & Voting'))).pop();
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Antrean Lagu Jukebox & Voting'), findsNothing);
  });

  testWidgets('Lihat Peta (Maps) dialog fits 320x568 with textScale 1.5 and active keyboard viewInsets without overflow', (tester) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300.0);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.trueDarkTheme,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
          ),
          child: child!,
        ),
        home: const StoreProfileScreen(
          initialStore: {
            'id': 35,
            'name': 'Kedai Peta',
            'slug': 'kedai-peta',
            'store_type': 'coffeeshop',
            'is_open': true,
            'address': 'Jl. Merdeka No. 10, Bandung',
            'latitude': -6.9175,
            'longitude': 107.6191,
            'products': [],
          },
        ),
      ),
    );
    await tester.pump();

    await Scrollable.ensureVisible(
      tester.element(find.text('Lihat Peta (Maps)')),
      alignment: 0.5,
    );
    await tester.pump();
    await tester.tap(find.text('Lihat Peta (Maps)'));
    await tester.pump();

    expect(find.text('Lokasi Kedai Peta'), findsOneWidget);
    expect(find.text('GPS: -6.917500, 107.619100'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Tutup'));
    await tester.pump();
    await tester.tap(find.text('Tutup'));
    for (var i = 0; i < 12; i++) {
      await tester.pump(const Duration(milliseconds: 30));
      expect(tester.takeException(), isNull);
    }
    expect(find.text('Lokasi Kedai Peta'), findsNothing);
  });
}
