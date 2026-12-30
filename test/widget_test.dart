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
    await tester
        .pumpWidget(const ProviderScope(child: PuzzleApp(showSplash: false)));
    await tester.pumpAndSettle();
  }

  testWidgets('main screen presents premium 2048 destinations', (tester) async {
    await pumpApp(tester);

    expect(find.text('2048'), findsWidgets);
    expect(find.text('Puzzle Game'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('BEST'), findsOneWidget);
    expect(find.text('New Game'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    expect(find.text('Restart'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
    expect(find.byTooltip('Statistics'), findsOneWidget);
    expect(find.byTooltip('Help'), findsOneWidget);
    expect(find.text('Classic\nMode'), findsOneWidget);
  });

  testWidgets('statistics and help destinations open from the main screen',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.byTooltip('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Statistics'), findsWidgets);
    expect(find.text('Total Games'), findsOneWidget);
    expect(find.text('Win Percentage'), findsOneWidget);
    expect(find.text('Highest Tile'), findsOneWidget);
    expect(find.text('Average Score'), findsOneWidget);

    await tester.tap(find.byTooltip('Back').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Help'));
    await tester.pumpAndSettle();
    expect(find.text('How to Play?'), findsOneWidget);
    expect(
        find.text('Merge equal tiles to get higher numbers.'), findsOneWidget);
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

    await tester.tap(find.text('About Application'));
    await tester.pumpAndSettle();
    expect(find.text('VERSION 1.0.5'), findsOneWidget);
  });

  testWidgets('new game and undo controls respond on the board',
      (tester) async {
    await pumpApp(tester);

    await tester.tap(find.text('New Game'));
    await tester.pumpAndSettle();
    expect(find.text('SCORE'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.pump();
    expect(find.text('Undo'), findsOneWidget);
  });
}
