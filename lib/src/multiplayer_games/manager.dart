import 'package:discord/discord.dart';

final class MultiplayerGameRegistry {
  final Map<String, MultiplayerGameManager> games = {};

  MultiplayerGameManager? lookup(String code) {
    return games[code];
  }

  String generateCode({int length = 4, String selection = "abcdefghijklmnopqrstuvwxyz"}) {
    final all = selection.split("");
    return List.generate(length, (_) => all.random()).join("");
  }

  String? newCode() {
    int i = 0;
    String code = generateCode();

    while (games.containsKey(code)) {
      if (i > 100) {
        Logger.error("newCode", "After $i tries, couldn't come up with code. Last try: '$code', all current: ${games.keys.map((x) => "'$x'").join(", ")}");
        return null;
      }

      i++;
      code = generateCode();
    }

    return code;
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
    if (context.bot.games.games.values.any((x) => x.game.hasPlayer(context.userId))) {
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
    bot.games.games[code] = this;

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
