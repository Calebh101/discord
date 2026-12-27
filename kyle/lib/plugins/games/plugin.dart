import 'package:discord/discord.dart';
import 'package:kyle/plugins/games/blackjack.dart';
import 'package:kyle/plugins/games/gtn.dart';

final class KyleGamesPlugin extends DiscordPlugin {
  @override
  DiscordPluginInfo get info => .new("games");

  @override
  List<MultiplayerGame> games(DiscordBot bot) {
    return [
      GuessTheNumberGame(),
      BlackjackGame(),
    ];
  }
}
