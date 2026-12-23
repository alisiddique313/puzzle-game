import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_game/adventure_mode.dart';

void main() {
  test('provides thirty progressively unlocked adventure levels', () {
    expect(AdventureLevel.all, hasLength(30));
    expect(AdventureLevel.all.first.number, 1);
    expect(AdventureLevel.all.last.number, 30);
    expect(AdventureLevel.all.first.targetTile, lessThan(AdventureLevel.all.last.targetTile));
  });

  test('only the first level is unlocked for a new player', () {
    const progress = AdventureProgress();
    expect(progress.isUnlocked(1), isTrue);
    expect(progress.isUnlocked(2), isFalse);
    expect(progress.completedLevels, 0);
    expect(progress.totalStars, 0);
  });

  test('completing a level unlocks the next level and stores stars', () {
    const progress = AdventureProgress();
    final next = progress.complete(1, 2);
    expect(next.isUnlocked(1), isTrue);
    expect(next.isUnlocked(2), isTrue);
    expect(next.starsFor(1), 2);
    expect(next.completedLevels, 1);
    expect(next.totalStars, 2);
  });

  test('replaying a level never reduces its best star result', () {
    final progress = const AdventureProgress().complete(1, 3).complete(1, 1);
    expect(progress.starsFor(1), 3);
  });

  test('progress survives JSON serialization', () {
    final original = const AdventureProgress()
        .complete(1, 3)
        .complete(2, 2)
        .complete(3, 1);
    final restored = AdventureProgress.fromJson(original.toJson());
    expect(restored.highestUnlocked, 4);
    expect(restored.starsFor(1), 3);
    expect(restored.starsFor(2), 2);
    expect(restored.totalStars, 6);
  });

  test('progress input is safely clamped', () {
    final progress = AdventureProgress.fromJson({
      'highestUnlocked': 99,
      'stars': {'1': 8, '0': 3, '31': 2, '2': -4},
    });
    expect(progress.highestUnlocked, 30);
    expect(progress.starsFor(1), 3);
    expect(progress.starsFor(2), 0);
    expect(progress.starsFor(31), 0);
  });
}
