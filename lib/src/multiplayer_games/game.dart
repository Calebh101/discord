import 'package:discord/discord.dart';
import 'package:meta/meta.dart';

abstract class MultiplayerGame {
  MultiplayerGameSettings get settings;

  @nonVirtual
  final List<GamePlayer> players = [];

  @nonVirtual bool started = false;
  @nonVirtual bool stopped = false;

  @mustCallSuper
  Future<String?> onPlayerJoin(GameRealPlayer player) async {
    final maxPlayers = settings.maxPlayers;
    if (maxPlayers != null && players.length >= maxPlayers) return "This game is full.";

    players.add(player);
    return null;
  }

  @mustCallSuper
  Future<String?> onBotJoin(GameBotPlayer bot) async {
    final maxPlayers = settings.maxPlayers;
    if (maxPlayers != null && players.length >= maxPlayers) return "This game is full.";

    players.add(bot);
    return null;
  }

  @mustCallSuper
  Future<void> onPlayerLeave(GameRealPlayer player) async {
    players.remove(player);
  }

  @mustCallSuper
  @mustBeOverridden
  Future<void> onPlayerLeaveUnexpected(GameRealPlayer player, UnexpectedPlayerLeaveException error) async {
    players.remove(player);

    if (players.isEmpty) {
      onGameForceStop();
    }
  }

  @mustCallSuper
  Future<void> onGameStop() async {
    stopped = true;
  }

  @mustCallSuper
  @mustBeOverridden
  Future<void> onGameForceStop() async {
    stopped = true;
  }

  void onGameStart(GameContext context);
}

class MultiplayerGameSettings({
  required final String id,
  required final String name,
  required final String description,
  required final int minPlayers,
  final int? maxPlayers,
  final bool allowBots = false,
});

abstract class GamePlayer {
  final String name;
  final String id;

  new({required this.name, required this.id});

  @override
  bool operator ==(Object other) {
    return other is GamePlayer && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class GameRealPlayer extends GamePlayer {
  final User user;
  final DmChannel channel;

  new({required this.user, required this.channel}) : super(name: user.globalName ?? user.username, id: user.id.toString());
}

class GameBotPlayer extends GamePlayer {
  new({required super.name, required int id}) : super(id: id.toString());
}

class GameContext({
  required final TextChannel publicChannel,
});
