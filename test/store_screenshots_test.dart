import 'dart:io';

import 'package:tande/data/repositories/mock/mock_store.dart';
import 'package:tande/features/explore/explore_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

/// Play Store phone screenshots, rendered from the real screens at 9:16.
///
/// Skip unless explicitly requested so the normal `flutter test` run never
/// writes files:
///
/// ```bash
/// flutter test test/store_screenshots_test.dart \
///   --dart-define=STORE_SCREENSHOTS=true --update-goldens
/// ```
///
/// Output: `store/screenshots/*.png` (1440×2560). The map is deliberately
/// omitted: tests replace the tile provider with a transparent fake, so it
/// would ship a grey rectangle. Capture the map shot on a device instead.
const storeScreenshotsEnabled = bool.fromEnvironment('STORE_SCREENSHOTS');

void main() {
  setUp(MockStore().reset);

  setUpAll(() async {
    // The test renderer has no system fonts: without the bundled family and
    // the SDK icon font every glyph is a box.
    Future<void> load(String family, String path) async {
      final file = File(path);
      if (!file.existsSync()) return;
      await (FontLoader(family)..addFont(
            Future.value(ByteData.sublistView(file.readAsBytesSync())),
          ))
          .load();
    }

    await load('PlusJakartaSans', 'assets/fonts/PlusJakartaSans-Variable.ttf');
    final flutterRoot =
        Platform.environment['FLUTTER_ROOT'] ??
        '/home/agustin/snap/flutter/common/flutter';
    await load(
      'MaterialIcons',
      '$flutterRoot/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  Future<void> phone(WidgetTester tester) async {
    // 1440×2560 is exactly 9:16, the safest Play Store phone screenshot.
    tester.view.physicalSize = const Size(1440, 2560);
    tester.view.devicePixelRatio = 2.5;
    addTearDown(tester.view.reset);
  }

  Future<void> shot(WidgetTester tester, String name) async {
    await expectLater(
      find.byType(MaterialApp),
      matchesGoldenFile('../store/screenshots/$name.png'),
    );
  }

  Future<void> openTab(WidgetTester tester, IconData icon) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.byIcon(icon),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('explorar', (tester) async {
    await phone(tester);
    await tester.pumpWidget(appHarness(initialView: ExploreView.list));
    await tester.pumpAndSettle();
    await shot(tester, '01-explorar');
  }, skip: !storeScreenshotsEnabled);

  testWidgets('detalle', (tester) async {
    await phone(tester);
    // The test renderer has no map tiles (they would be a grey rectangle),
    // so this shot uses the same event without a pin: the info card, contact
    // and CTA carry the screen instead.
    final store = MockStore();
    final index = store.tournaments.indexWhere((t) => t.id == 't-1');
    store.tournaments[index] = store.tournaments[index].copyWith(
      location: () => null,
    );
    await tester.pumpWidget(appHarness(initialView: ExploreView.list));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Copa Centro 7v7'));
    await tester.pumpAndSettle();
    await shot(tester, '02-detalle');
  }, skip: !storeScreenshotsEnabled);

  testWidgets('inscripciones', (tester) async {
    await phone(tester);
    await tester.pumpWidget(appHarness(initialView: ExploreView.list));
    await tester.pumpAndSettle();
    await openTab(tester, Icons.confirmation_num_outlined);
    await shot(tester, '03-inscripciones');
  }, skip: !storeScreenshotsEnabled);

  testWidgets('organizar', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      appHarness(signedInAs: 'u-org-1', initialView: ExploreView.list),
    );
    await tester.pumpAndSettle();
    await openTab(tester, Icons.emoji_events_outlined);
    await shot(tester, '04-organizar');
  }, skip: !storeScreenshotsEnabled);

  testWidgets('solicitudes', (tester) async {
    await phone(tester);
    await tester.pumpWidget(
      appHarness(signedInAs: 'u-org-1', initialView: ExploreView.list),
    );
    await tester.pumpAndSettle();
    await openTab(tester, Icons.emoji_events_outlined);
    await tester.tap(find.text('Copa Centro 7v7').first);
    await tester.pumpAndSettle();
    expect(find.text('Solicitudes'), findsOneWidget);
    await shot(tester, '05-solicitudes');
  }, skip: !storeScreenshotsEnabled);

  testWidgets('perfil', (tester) async {
    await phone(tester);
    // The seeded demo player has no birth date, which shows the "incomplete
    // profile" banner; a store shot wants the finished profile.
    final store = MockStore();
    final index = store.profiles.indexWhere((p) => p.id == 'u-player-1');
    store.profiles[index] = store.profiles[index].copyWith(
      birthDate: () => DateTime(1995, 5, 20),
    );
    await tester.pumpWidget(appHarness(initialView: ExploreView.list));
    await tester.pumpAndSettle();
    await openTab(tester, Icons.person_outline);
    await shot(tester, '06-perfil');
  }, skip: !storeScreenshotsEnabled);
}
