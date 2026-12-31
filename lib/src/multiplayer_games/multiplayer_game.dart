import 'dart:async';

import 'package:collection/collection.dart';
import 'package:discord/discord.dart';
import 'package:meta/meta.dart';

abstract class MultiplayerGame {
  MultiplayerGameInfo get info;

  @nonVirtual
  final List<GamePlayer> players = [];

  @nonVirtual
  final List<Snowflake> bannedForThisGame = [];

  @nonVirtual StreamController<(GameRealPlayer player, UnexpectedPlayerLeaveException error)> onPlayerLeaveUnexpectedStream = .broadcast();
  @nonVirtual StreamController<bool> onGameStopStream = .broadcast();

  @nonVirtual bool started = false;
  @nonVirtual bool stopped = false;

  @nonVirtual
  bool get shouldHalt => stopped;

  @mustCallSuper
  Future<String?> onPlayerJoin(GameRealPlayer player) async {
    if (started) return "This game has already started.";
    if (stopped) return "This game has already stopped.";

    final maxPlayers = info.maxPlayers;
    if (maxPlayers != null && players.length >= maxPlayers) return "This game is full.";

    if (bannedForThisGame.contains(player.user.id)) return "You can't join this game.";

    players.add(player);
    return null;
  }

  @mustCallSuper
  Future<String?> onBotJoin(GameBotPlayer bot) async {
    if (started) return "This game has already started.";
    if (stopped) return "This game has already stopped.";

    final maxPlayers = info.maxPlayers;
    if (maxPlayers != null && players.length >= maxPlayers) return "This game is full.";

    players.add(bot);
    return null;
  }

  @mustCallSuper
  Future<void> onPlayerLeave(GameRealPlayer player, {bool kicked = false}) async {
    players.remove(player);
  }

  @mustCallSuper
  Future<void> onBotLeave(GameBotPlayer bot) async {
    players.remove(bot);
  }

  @mustCallSuper
  @mustBeOverridden
  Future<void> onPlayerLeaveUnexpected(GameRealPlayer player, UnexpectedPlayerLeaveException error) async {
    if (!players.contains(player)) return;
    players.remove(player);
    onPlayerLeaveUnexpectedStream.sink.add((player, error));

    if (players.none((x) => x is GameRealPlayer)) {
      onGameForceStop();
    }
  }

  @mustCallSuper
  Future<void> onGameStop() async {
    stopped = true;
    onGameStopStream.sink.add(false);
  }

  @mustCallSuper
  @mustBeOverridden
  Future<void> onGameForceStop() async {
    stopped = true;
    onGameStopStream.sink.add(true);
  }

  Future<void> onGameStart(GameContext context);

  @mustCallSuper
  Future<void> gameEnded() async {
    stopped = true;
  }

  GameRealPlayer? getPlayerById(Snowflake id) {
    return players.firstWhereOrNull((x) => x is GameRealPlayer && x.id == id.toString()) as GameRealPlayer?;
  }

  Future<Message?> tryMessagePlayer(GameRealPlayer player, MessageBuilder builder) async {
    if (stopped) return null;

    try {
      return await player.channel.sendMessage(builder);
    } catch (e) {
      if (!players.contains(player)) return null;
      Logger.warn("Game.${info.id}", "Unable to DM player ${player.user.id} (channel=${player.channel.id}): $e");
      await onPlayerLeaveUnexpected(player, PlayerDMFailException(player.user, e));
      return null;
    }
  }

  Future<List<Message?>>? tryMessageAllPlayers(MessageBuilder Function(GameRealPlayer player) builder, {List<GamePlayer> except = const []}) async {
    if (stopped) return [];

    return Future.wait(players.whereType<GameRealPlayer>().where((x) {
      return !except.any((y) => x.id == y.id);
    }).mapToList((player) {
      return tryMessagePlayer(player, builder(player));
    }));
  }

  bool hasPlayer(Snowflake id) {
    return players.any((x) => x.id == id.toString());
  }
}

class MultiplayerGameInfo({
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
  static final bidi = RegExp(r'[\u061C\u200E\u200F\u202A-\u202E\u2066-\u2069]');
  static final zalgo = RegExp(r'(\p{Mn}{2})\p{Mn}+', unicode: true);

  final User user;
  final DmChannel channel;

  new({required this.user, required this.channel}) : super(
    name: escapeMarkdown((user.globalName ?? user.username).replaceAll(bidi, '').replaceAllMapped(zalgo, (m) => m[1]!)),
    id: user.id.toString(),
  );
}

class GameBotPlayer extends GamePlayer {
  new({required super.name, required super.id});
}

class GameContext({
  required final DiscordBot bot,
  required final NyxxGateway client,
  required final MultiplayerGameManager manager,
  required final TextChannel publicChannel,
});
