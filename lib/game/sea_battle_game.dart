import 'dart:io';
import '../ai/ai.dart';
import '../models/battlefield.dart';
import '../models/ship.dart';
import '../models/enums.dart';
import '../ui/console_renderer.dart';
import '../utils/coords.dart';

/// Основной класс игры "Морской бой"
class SeaBattleGame {
  late BattleField player1Field;
  late BattleField player2Field;
  late AI ai;
  final bool isPlayerVsAI;

  bool isPlayer1Turn = true;
  int player1Wins = 0;
  int player2Wins = 0;
  int totalShots = 0;
  int hits = 0;

  final _ui = ConsoleRenderer();

  SeaBattleGame({required this.isPlayerVsAI}) {
    player1Field = BattleField();
    player2Field = BattleField();
    ai = AI(player2Field);
  }

  /// Запуск игры
  void start() {
    stdout.writeln('=== МОРСКОЙ БОЙ ===');
    if (isPlayerVsAI) {
      _setupVsAI();
    } else {
      _setupVsPlayer();
    }
    _loop();
  }

  /// Подготовка игры "игрок против компьютера"
  void _setupVsAI() {
    stdout.writeln('\nРасстановка кораблей компьютера...');
    player2Field.placeShipsRandomly();

    stdout.writeln('\nРасстановка ваших кораблей...');
    stdout.writeln('Автоматически? (y/n)');
    final ans = stdin.readLineSync();
    if (ans?.toLowerCase() == 'y') {
      player1Field.placeShipsRandomly();
    } else {
      _manualPlacement(player1Field);
    }
  }

  /// Подготовка игры "игрок против игрока"
  void _setupVsPlayer() {
    stdout.writeln('\nИгрок 1, расстановка кораблей:');
    _manualPlacement(player1Field);
    stdout.writeln('\n' * 10);
    stdout.writeln('Игрок 2, расстановка кораблей:');
    _manualPlacement(player2Field);
  }

  /// Ручное размещение кораблей
  void _manualPlacement(BattleField field) {
    final sizes = [4, 3, 3, 2, 2, 2, 1, 1, 1, 1];
    var placed = 0;
    while (placed < sizes.length) {
      stdout.writeln('\nВаше поле:');
      _ui.drawBoard(field, showShips: true);
      stdout.writeln('Размещение: ${sizes[placed]} палуб');
      stdout.write('Введите начальную координату (например, A1): ');
      final coord = stdin.readLineSync();
      final p = Coords.parse(coord);
      if (p == null) {
        stdout.writeln('Ошибка формата.');
        continue;
      }
      stdout.write('Горизонтально? (y/n): ');
      final isH = stdin.readLineSync()?.toLowerCase() == 'y';
      if (field.placeShip(Ship(sizes[placed], p, isH))) {
        placed++;
      } else {
        stdout.writeln('Не удалось разместить. Попробуйте другое место.');
      }
    }
    stdout.writeln('Все корабли расставлены!');
    _ui.drawBoard(field, showShips: true);
  }

  /// Основной игровой цикл
  void _loop() {
    while (true) {
      stdout.writeln('\n' * 3);
      _drawState();

      if (isPlayerVsAI) {
        if (isPlayer1Turn) {
          _playerTurn(player2Field, 'Ваш ход');
        } else {
          _aiTurn();
        }
      } else {
        if (isPlayer1Turn) {
          stdout.writeln('=== Ход Игрока 1 ===');
          _playerTurn(player2Field, 'Игрок 1');
        } else {
          stdout.writeln('=== Ход Игрока 2 ===');
          _playerTurn(player1Field, 'Игрок 2');
        }
      }

      totalShots++;

      if (player2Field.allShipsSunk) {
        _win('Игрок 1');
        break;
      } else if (player1Field.allShipsSunk) {
        _win(isPlayerVsAI ? 'Компьютер' : 'Игрок 2');
        break;
      }
      isPlayer1Turn = !isPlayer1Turn;
    }
  }

  /// Ход игрока
  void _playerTurn(BattleField targetField, String who) {
    while (true) {
      stdout.write('$who, введите координаты выстрела (например, A1): ');
      final input = stdin.readLineSync();
      final target = Coords.parse(input);
      if (target == null) {
        stdout.writeln('Ошибка формата.');
        continue;
      }
      final res = targetField.shoot(target);
      if (res == ShotResult.hit || res == ShotResult.sunk) hits++;
      stdout.writeln(_ui.shotMessage(res));
      break;
    }
  }

  /// Ход компьютера
  void _aiTurn() {
    stdout.writeln('Ход компьютера...');
    sleep(const Duration(seconds: 1));
    final target = ai.makeSmartMove();
    final res = player1Field.shoot(target);
    if (res == ShotResult.hit || res == ShotResult.sunk) hits++;
    stdout.writeln('Компьютер стреляет в ${Coords.toHuman(target)}');
    stdout.writeln(_ui.shotMessage(res));
  }

  /// Вывод состояния игры (доски и статистики)
  void _drawState() {
    if (isPlayerVsAI) {
      stdout.writeln('=== ВАШЕ ПОЛЕ ===');
      _ui.drawBoard(player1Field, showShips: true);
      stdout.writeln('\n=== ПОЛЕ КОМПЬЮТЕРА ===');
      _ui.drawBoard(player2Field, showShips: false);
    } else {
      if (isPlayer1Turn) {
        stdout.writeln('=== ПОЛЕ ИГРОКА 2 (противник) ===');
        _ui.drawBoard(player2Field, showShips: false);
      } else {
        stdout.writeln('=== ПОЛЕ ИГРОКА 1 (противник) ===');
        _ui.drawBoard(player1Field, showShips: false);
      }
    }
    final acc = totalShots > 0 ? (hits / totalShots * 100) : 0.0;
    stdout.writeln('\nСтатистика:');
    stdout.writeln('Точность: ${acc.toStringAsFixed(1)}%');
    stdout.writeln(
      'Счет: Игрок 1 - $player1Wins, ${isPlayerVsAI ? 'Компьютер' : 'Игрок 2'} - $player2Wins',
    );
  }

  /// Обработка победы
  void _win(String winner) {
    stdout.writeln('\n==============================================');
    stdout.writeln('!!!ПОБЕДА!!!  $winner выиграл игру!');
    stdout.writeln('==============================================');
    if (winner == 'Игрок 1')
      player1Wins++;
    else
      player2Wins++;
    _finalStats();
    _replay();
  }

  /// Финальная статистика
  void _finalStats() {
    final acc = totalShots > 0 ? (hits / totalShots * 100) : 0.0;
    stdout.writeln('\nФИНАЛЬНАЯ СТАТИСТИКА:');
    stdout.writeln('Всего выстрелов: $totalShots');
    stdout.writeln('Попаданий: $hits');
    stdout.writeln('Точность: ${acc.toStringAsFixed(1)}%');
    stdout.writeln('Оставшиеся корабли:');
    stdout.writeln(
      ' - Игрок 1: ${player1Field.ships.where((s) => !s.isSunk).length}',
    );
    stdout.writeln(
      ' - ${isPlayerVsAI ? 'Компьютер' : 'Игрок 2'}: ${player2Field.ships.where((s) => !s.isSunk).length}',
    );
  }

  void _replay() {
    stdout.writeln('\nХотите сыграть еще раз? (y/n)');
    final ans = stdin.readLineSync();
    if (ans?.toLowerCase() == 'y') {
      player1Field = BattleField();
      player2Field = BattleField();
      ai = AI(player2Field);
      isPlayer1Turn = true;
      totalShots = 0;
      hits = 0;
      stdout.writeln('\n' * 5);
      start();
    } else {
      stdout.writeln('Спасибо за игру!');
      exit(0);
    }
  }
}
