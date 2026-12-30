import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:puzzle_game/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester
        .pumpWidget(const ProviderScope(child: PuzzleApp(showSplash: false)));
    await tester.pumpAndSettle();
  }

  testWidgets('home screen presents casual destinations', (tester) async {
    await pumpApp(tester);

    expect(find.text('Adventure'), findsOneWidget);
    expect(find.text('Classic'), findsOneWidget);
    expect(find.text('More Games'), findsOneWidget);
    expect(find.text('Best Score  0'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('Statistics'), findsOneWidget);
    expect(find.byTooltip('Help'), findsOneWidget);
  });

  testWidgets('classic mode opens the game board and score panels',
      (tester) async {
    await pumpApp(tester);

    await tester.ensureVisible(find.text('Classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Classic'));
    await tester.pumpAndSettle();
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
  });

  testWidgets('statistics and help destinations open from the home screen',
      (tester) async {
    await pumpApp(tester);

    await tester.ensureVisible(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsWidgets);
    expect(find.text('Total Games'), findsOneWidget);
    expect(find.text('Win Percentage'), findsOneWidget);

    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byTooltip('Help'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Help'));
    await tester.pumpAndSettle();
    expect(find.text('How to Play?'), findsOneWidget);
    expect(find.text('Got it!'), findsOneWidget);
  });

  testWidgets('settings screen exposes audio, theme, and about actions',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Sound Effects'), findsOneWidget);
    expect(find.text('Background Music'), findsOneWidget);
    expect(find.text('Vibration'), findsOneWidget);
    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('Reset Statistics'), findsOneWidget);
    expect(find.text('About Application'), findsOneWidget);

    await tester.ensureVisible(find.text('About Application'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('About Application'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('VERSION 1.0.7'));
    await tester.pumpAndSettle();
    expect(find.text('VERSION 1.0.7'), findsOneWidget);
  });
}
