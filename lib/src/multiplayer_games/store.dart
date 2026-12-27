import 'package:discord/discord.dart';

final class MultiplayerGameStore {
  final List<MultiplayerGame> games = [];

  void add(MultiplayerGame game) {
    games.add(game);
  }

  void addAll(List<MultiplayerGame> games) {
    for (final x in games) {
      add(x);
    }
  }
}
