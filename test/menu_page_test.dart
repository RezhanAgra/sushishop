import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:sushishop/Front-end/components/food_tile.dart';
import 'package:sushishop/Front-end/models/shop.dart';
import 'package:sushishop/Front-end/pages/food_details_page.dart';
import 'package:sushishop/Front-end/pages/menu_page.dart';

import 'fake_repository.dart';

void main() {
  setUpAll(() => GoogleFonts.config.allowRuntimeFetching = false);

  Widget app(Shop shop) => ChangeNotifierProvider.value(
        value: shop,
        child: const MaterialApp(home: MenuPage()),
      );

  testWidgets('menu animates in and opens details via tap', (tester) async {
    final shop = Shop(FakeShopRepository());
    await shop.load();
    await tester.pumpWidget(app(shop));
    // Entrance animations run; the floating image loops forever, so pump a
    // fixed time instead of pumpAndSettle.
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(FoodTile), findsWidgets);
    await tester.tap(find.byType(FoodTile).first);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(FoodDetailsPages), findsOneWidget);
  });

  testWidgets('search with no match shows empty message', (tester) async {
    final shop = Shop(FakeShopRepository());
    await shop.load();
    await tester.pumpWidget(app(shop));
    await tester.pump(const Duration(seconds: 2));
    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('No menu matches "zzz"'), findsOneWidget);
    expect(find.byType(FoodTile), findsNothing);
  });
}
