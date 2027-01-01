import 'dart:async';

import 'package:discord/discord.dart';
import 'package:discord/plugins.dart';
import 'package:kyle/plugins/games/blackjack.dart';
import 'package:kyle/plugins/games/gtn.dart';
import 'package:kyle/plugins/games/uno.dart';

part 'plugin.g.dart';

final class KyleGamesPlugin extends DiscordPlugin {
  @override
  DiscordPluginInfo get info => .new("games");

  @override
  List<DiscordPlugin> plugins(DiscordBot bot) {
    return [
      MultiplayerGamesPlugin(),
    ];
  }

  @override
  List<TopLevelCommand> commands(DiscordBot bot) {
    return [
      GamesCommand(),
    ];
  }

  @override
  FutureOr<void> onClose(DiscordBot bot, int code) async {
    await bot.games.closeAllGames();
  }
}

final class GamesCommand extends TopLevelParentCommand {
  @override
  TopLevelCommandInfo get info => .new(name: "new-game", description: "Start a new game!");

  @override
  CommandData build(BuildContext context) {
    return buildCommand(context, commandOptions);
  }

  @Subcommand("guess-the-number", "Guess the number!")
  void guesstheNumber(
    DiscordContext context,
    @IntOption("minimum", "Minimum number to guess, inclusive.") int min,
    @IntOption("maximum", "Maximum number to guess, inclusive.") int max,
    @BoolOption("private", "Whether this game should not be shown in autocomplete.") bool? private,
  ) async {
    MultiplayerGameManager(bot: context.bot, game: GuessTheNumberGame(min: min, max: max), private: private ?? false).create(context);
  }

  @Subcommand("blackjack", "Blackjack!")
  void blackjack(
    DiscordContext context,
    @IntOption("rounds", "How many rounds to play!", minValue: 1, maxValue: 20) int rounds,
    @BoolOption("private", "Whether this game should not be shown in autocomplete.") bool? private,
  ) async {
    MultiplayerGameManager(bot: context.bot, game: BlackjackGame(rounds: rounds), private: private ?? false).create(context);
  }

  @Subcommand("uno", "Uno!")
  void uno(
    DiscordContext context,
    @BoolOption("stacking", "Allow stacking draw 2's on draw 2's and draw 4's on draw 4's and draw 2's. Defaults to true.") bool? stacking,
    @BoolOption("private", "Whether this game should not be shown in autocomplete.") bool? private,
  ) async {
    MultiplayerGameManager(bot: context.bot, game: UnoGame(stacking: stacking ?? true), private: private ?? false).create(context);
  }
}
