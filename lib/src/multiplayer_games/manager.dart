import 'package:discord/discord.dart';

final class MultiplayerGameRegistry {
  final Map<String, MultiplayerGameManager> registry = {};

  Iterable<MultiplayerGameManager> get allGames {
    filter();
    return registry.values.where((x) => !x.game.stopped);
  }

  MultiplayerGameManager? lookup(String code) {
    filter();
    return registry[code];
  }

  MultiplayerGameManager? removeGame(String code) {
    return registry.remove(code);
  }

  void filter() {
    registry.removeWhere((_, manager) {
      return manager.game.stopped;
    });
  }

  String generateCode({int length = 4, String selection = "abcdefghijklmnopqrstuvwxyz"}) {
    final all = selection.split("");
    return List.generate(length, (_) => all.random()).join("");
  }

  String? newCode() {
    int i = 0;
    String code = generateCode();

    while (registry.containsKey(code)) {
      if (i > 100) {
        Logger.error("newCode", "After $i tries, couldn't come up with code. Last try: '$code', all current: ${registry.keys.map((x) => "'$x'").join(", ")}");
        return null;
      }

      i++;
      code = generateCode();
    }

    return code;
  }

  Future<void> closeAllGames() async {
    int count = 0;

    for (final manager in registry.values) {
      if (manager.game.stopped || !manager.game.started) continue;
      count++;
      await manager.game.onGameForceStop();
    }

    Logger.print("Games", "Stopped $count/${registry.length} games...");
  }
}

final class MultiplayerGameManager<T extends MultiplayerGame> {
  final DiscordBot bot;
  final T game;
  final bool private;

  late final User owner;
  late final String code;

  new({required this.bot, required this.game, required this.private});

  Future<void> create(DiscordContext context) async {
    if (context.bot.games.allGames.any((x) => x.game.hasPlayer(context.userId))) {
      return context.respond(.new(
        content: "You're already in a game! You can't make another one...",
      ));
    }

    owner = context.user;
    await context.acknowledge();
    final c = bot.games.newCode();

    if (c == null) {
      return context.respond(.new(
        content: "I couldn't generate a game code...",
      ));
    }

    code = c;
    bot.games.registry[code] = this;

    late DmChannel dms;

    try {
      dms = await context.client.users.createDm(context.userId);

      await dms.sendMessage(.new(
        content: "**This is your game of ${game.info.name}!**\nMake sure to start it soon!\n\nCode: `$code`",
      ));
    } catch (e) {
      Logger.warn("Games", "Couldn't DM user ${context.userId}: $e");
      return context.respond(.new(content: "I couldn't DM you! :("));
    }

    final player = GameRealPlayer(user: context.user, channel: dms);
    game.players.add(player);

    await context.respond(.new(
      content: "**Your game of ${game.info.name} is ready!**\nCode: `$code`",
    ));
  }
}
