import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musik_m3u_player/screens/store_profile_screen.dart';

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
}
