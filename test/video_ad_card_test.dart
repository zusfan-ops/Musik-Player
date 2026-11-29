import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:musik_m3u_player/widgets/store_management_sheets.dart';

void main() {
  testWidgets(
    'NativeAdCard video renders thumbnail overlay first and opens popup on tap',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: SizedBox(
                width: 360,
                height: 280,
                child: NativeAdCard(
                  ad: {
                    'id': 0,
                    'title': 'Rental store',
                    'description': 'Promo sewa motor harian',
                    'media_type': 'video',
                    'media_url': 'https://example.com/ad.mp4',
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('VIDEO'), findsOneWidget);
      expect(find.byIcon(Icons.play_arrow_rounded), findsOneWidget);
      expect(find.text('Ketuk untuk putar video iklan'), findsOneWidget);
      expect(find.byIcon(Icons.campaign_rounded), findsNothing);

      await tester.tap(find.byType(NativeAdCard));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsOneWidget);
      expect(find.byIcon(Icons.close_rounded), findsOneWidget);
      expect(find.text('Promo sewa motor harian'), findsNWidgets(2));

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pumpAndSettle();

      expect(find.byType(Dialog), findsNothing);
    },
  );
}
