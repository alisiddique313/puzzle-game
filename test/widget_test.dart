import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:puzzle_game/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('home screen shows the 2048 game destinations', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: PuzzleApp()),
    );
    await tester.pumpAndSettle();

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('PUZZLE'), findsOneWidget);
    expect(find.text('Play'), findsOneWidget);
    expect(find.text('Continue game'), findsOneWidget);
    expect(find.text('Statistics'), findsOneWidget);
    expect(find.text('How to play'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
