import 'dart:math';

/// Корабль на поле
class Ship {
  final int size; // количество палуб
  final Point<int> startPosition; // начальная координата
  final bool isHorizontal; // ориентация
  final List<bool> hits; // попадания по палубам

  Ship(this.size, this.startPosition, this.isHorizontal)
    : hits = List.filled(size, false);

  /// Потоплен ли корабль (все палубы подбиты)
  bool get isSunk => hits.every((h) => h);
}
