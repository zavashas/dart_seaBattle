import 'dart:io';
import 'package:sea_battle_game/game/sea_battle_game.dart';

void main() {
  print('Выберите режим игры:');
  print('1 - Игрок против компьютера');
  print('2 - Игрок против игрока');

  String? choice = stdin.readLineSync();
  final isPlayerVsAI = choice == '1';

  final game = SeaBattleGame(isPlayerVsAI: isPlayerVsAI);
  game.start();
}
