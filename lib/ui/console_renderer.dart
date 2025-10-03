import 'dart:io';
import '../models/battlefield.dart';
import '../models/enums.dart';

/// Отвечает за вывод игрового поля и сообщений в консоль
class ConsoleRenderer {
  /// Рисует игровое поле
  void drawBoard(BattleField field, {required bool showShips}) {
    stdout.writeln('   A B C D E F G H I J');
    for (int y = 0; y < BattleField.size; y++) {
      final buf = StringBuffer();
      buf.write('${y + 1}'.padLeft(2));
      buf.write(' ');
      for (int x = 0; x < BattleField.size; x++) {
        final c = field.grid[y][x];
        buf.write(_cellChar(c, showShips));
        buf.write(' ');
      }
      stdout.writeln(buf.toString());
    }
  }

  /// Возвращает символ для клетки
  String _cellChar(Cell c, bool showShips) {
    switch (c) {
      case Cell.empty:
        return '.';
      case Cell.ship:
        return showShips ? '■' : '.';
      case Cell.hit:
        return 'X';
      case Cell.miss:
        return '○';
      case Cell.dot:
        return '·';
      case Cell.sunk:
        return 'Х';
    }
  }

  /// Текст результата выстрела
  String shotMessage(ShotResult r) => switch (r) {
    ShotResult.hit => '!Попадание!',
    ShotResult.sunk => '!Корабль УБИТ!',
    ShotResult.miss => 'Мимо',
    ShotResult.repeat => '!!!Вы уже стреляли в эту клетку!!!',
  };
}
