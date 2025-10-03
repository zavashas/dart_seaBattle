import 'dart:math';
import 'ship.dart';
import 'enums.dart';

/// Модель игрового поля 10×10
class BattleField {
  static const int size = 10;

  final List<List<Cell>> grid;
  final List<Ship> ships;
  final Set<Point<int>> shots; // клетки, куда уже стреляли (попадания)
  final Set<Point<int>> missedShots; // клетки с промахами/точками вокруг

  BattleField()
    : grid = List.generate(size, (_) => List.filled(size, Cell.empty)),
      ships = <Ship>[],
      shots = <Point<int>>{},
      missedShots = <Point<int>>{};

  /// Проверяет, можно ли поставить корабль (границы + нет соприкосновений)
  bool canPlaceShip(Ship ship) {
    for (int i = 0; i < ship.size; i++) {
      final x = ship.startPosition.x + (ship.isHorizontal ? i : 0);
      final y = ship.startPosition.y + (ship.isHorizontal ? 0 : i);

      if (x < 0 || y < 0 || x >= size || y >= size) return false;

      // проверяем соседние клетки (включая диагонали)
      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          final nx = x + dx;
          final ny = y + dy;
          if (nx >= 0 && nx < size && ny >= 0 && ny < size) {
            if (grid[ny][nx] == Cell.ship) return false;
          }
        }
      }
    }
    return true;
  }

  /// Ставит корабль на поле (если можно)
  bool placeShip(Ship ship) {
    if (!canPlaceShip(ship)) return false;
    for (int i = 0; i < ship.size; i++) {
      final x = ship.startPosition.x + (ship.isHorizontal ? i : 0);
      final y = ship.startPosition.y + (ship.isHorizontal ? 0 : i);
      grid[y][x] = Cell.ship;
    }
    ships.add(ship);
    return true;
  }

  /// Случайная расстановка стандартного набора кораблей
  void placeShipsRandomly() {
    const shipSizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
    final rnd = Random();

    for (final s in shipSizes) {
      var placed = false;
      var tries = 0;
      while (!placed && tries < 200) {
        final isH = rnd.nextBool();
        final x = rnd.nextInt(size - (isH ? s : 0));
        final y = rnd.nextInt(size - (isH ? 0 : s));
        placed = placeShip(Ship(s, Point(x, y), isH));
        tries++;
      }
    }
  }

  /// Стреляет в клетку и возвращает результат
  ShotResult shoot(Point<int> target) {
    if (shots.contains(target) || missedShots.contains(target)) {
      return ShotResult.repeat;
    }

    for (final ship in ships) {
      for (int i = 0; i < ship.size; i++) {
        final x = ship.startPosition.x + (ship.isHorizontal ? i : 0);
        final y = ship.startPosition.y + (ship.isHorizontal ? 0 : i);
        if (x == target.x && y == target.y) {
          ship.hits[i] = true;
          shots.add(target);
          grid[y][x] = Cell.hit;

          if (ship.isSunk) {
            _markAroundSunkShip(ship);
            return ShotResult.sunk;
          }
          return ShotResult.hit;
        }
      }
    }

    missedShots.add(target);
    grid[target.y][target.x] = Cell.miss;
    return ShotResult.miss;
  }

  /// Ставит точки вокруг потопленного корабля и помечает палубы как sunk
  void _markAroundSunkShip(Ship ship) {
    for (int i = 0; i < ship.size; i++) {
      final x = ship.startPosition.x + (ship.isHorizontal ? i : 0);
      final y = ship.startPosition.y + (ship.isHorizontal ? 0 : i);

      grid[y][x] = Cell.sunk;

      for (int dx = -1; dx <= 1; dx++) {
        for (int dy = -1; dy <= 1; dy++) {
          final nx = x + dx;
          final ny = y + dy;
          if (nx >= 0 && nx < size && ny >= 0 && ny < size) {
            if (grid[ny][nx] == Cell.empty) {
              grid[ny][nx] = Cell.dot;
              missedShots.add(Point(nx, ny));
            }
          }
        }
      }
    }
  }

  /// Все корабли уничтожены
  bool get allShipsSunk => ships.every((s) => s.isSunk);
}
