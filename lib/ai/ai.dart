import 'dart:math';
import '../models/battlefield.dart';

/// логика умного противника (ИИ)
class AI {
  final BattleField playerField;
  final Random _rnd = Random();

  /// цели для добивания вокруг попаданий
  final List<Point<int>> _queue = [];
  Point<int>? _lastHit;
  bool _hunting = false;

  AI(this.playerField);

  Point<int> makeSmartMove() {
    // если было попадание - добавляем соседние клетки
    if (_lastHit != null && _hunting) {
      final dirs = [
        const Point(1, 0),
        const Point(-1, 0),
        const Point(0, 1),
        const Point(0, -1),
      ];
      for (final d in dirs) {
        final t = Point(_lastHit!.x + d.x, _lastHit!.y + d.y);
        if (_isValid(t) && !_queue.contains(t)) _queue.add(t);
      }
    }

    if (_queue.isNotEmpty) return _queue.removeAt(0);

    // случайный выбор по шахматной сетке
    for (int tries = 0; tries < 100; tries++) {
      final x = _rnd.nextInt(BattleField.size);
      final y = _rnd.nextInt(BattleField.size);
      if ((x + y) % 2 == 1) {
        final t = Point(x, y);
        if (_isValid(t)) return t;
      }
    }

    // если всё проверено - добираем оставшиеся клетки
    for (int x = 0; x < BattleField.size; x++) {
      for (int y = 0; y < BattleField.size; y++) {
        final t = Point(x, y);
        if (_isValid(t)) return t;
      }
    }
    return const Point(0, 0);
  }

  bool _isValid(Point<int> t) =>
      t.x >= 0 &&
      t.x < BattleField.size &&
      t.y >= 0 &&
      t.y < BattleField.size &&
      !playerField.shots.contains(t) &&
      !playerField.missedShots.contains(t);

  /// обновляем стратегию после выстрела
  void updateState(Point<int> target, String result) {
    if (result == 'Попадание') {
      _lastHit = target;
      _hunting = true;
    } else if (result == 'Потоплен') {
      _lastHit = null;
      _hunting = false;
      _queue.clear();
    }
  }
}
