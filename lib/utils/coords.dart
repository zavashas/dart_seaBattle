import 'dart:math';
import '../models/battlefield.dart';

/// Утилиты для преобразования координат
class Coords {
  /// Парсит строку (например, "A1") в точку на поле
  static Point<int>? parse(String? input) {
    if (input == null || input.isEmpty) return null;
    input = input.toUpperCase().replaceAll(' ', '');
    if (input.length < 2) return null;

    final letter = input[0];
    const letters = 'ABCDEFGHIJ';
    final x = letters.indexOf(letter);
    if (x < 0) return null;

    final numberPart = input.substring(1);
    final y = int.tryParse(numberPart);
    if (y == null || y < 1 || y > BattleField.size) return null;
    return Point(x, y - 1);
  }

  /// Преобразует точку в строку (например, (0,0) в "A1")
  static String toHuman(Point<int> p) => 'ABCDEFGHIJ'[p.x] + '${p.y + 1}';
}
