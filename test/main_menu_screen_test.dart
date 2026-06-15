import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pvz_fusion_reborn/views/main_menu_screen.dart';

void main() {
  testWidgets('main menu renders primary actions', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainMenuScreen(),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('CHƠI NGAY'), findsOneWidget);
    expect(find.text('CHỌN MÀN CHƠI'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
