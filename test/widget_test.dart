import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:puzzle_game/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen presents the redesigned game destinations', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PuzzleApp()));
    await tester.pumpAndSettle();

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('NUMBER LAB'), findsOneWidget);
    expect(find.text('Make every move count.'), findsOneWidget);
    expect(find.text('ADVENTURE MODE'), findsOneWidget);
    expect(find.text('CLASSIC MODE'), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('How to play'), findsOneWidget);
    expect(find.byTooltip('Settings'), findsOneWidget);
  });

  testWidgets('statistics and help destinations open from the home screen', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PuzzleApp()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Statistics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Statistics'));
    await tester.pumpAndSettle();
    expect(find.text('Your progress'), findsOneWidget);
    expect(find.text('PERSONAL BEST'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('How to play'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('How to play'));
    await tester.pumpAndSettle();
    expect(find.text('Build your way to 2048.'), findsOneWidget);
    expect(find.text('Swipe to move'), findsOneWidget);
  });

  testWidgets('classic mode opens the game board and score panels', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: PuzzleApp()));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('CLASSIC MODE'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('CLASSIC MODE'));
    await tester.pumpAndSettle();
    expect(find.text('YOUR BOARD'), findsOneWidget);
    expect(find.text('CURRENT SCORE'), findsOneWidget);
    expect(find.text('BEST SCORE'), findsOneWidget);
  });
}
