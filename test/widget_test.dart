import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:mini_katalog/main.dart';

void main() {
  testWidgets('catalog loads products and opens product detail', (tester) async {
    tester.view.physicalSize = const Size(900, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const MiniCatalogApp());
    await tester.pumpAndSettle();

    expect(find.text('mini katalog'), findsOneWidget);
    expect(find.text('Aster Masa Lambası'), findsOneWidget);

    await tester.tap(find.text('Aster Masa Lambası'));
    await tester.pumpAndSettle();
    expect(find.text('Ürün detayı'), findsOneWidget);
    expect(find.text('Sepete ekle'), findsOneWidget);
  });
}
