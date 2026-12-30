import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:discord/discord.dart';

part 'games.g.dart';

final class MultiplayerGamesPlugin extends DiscordPlugin {
  @override
  DiscordPluginInfo get info => .new("multiplayer-games");

  @override
  List<TopLevelCommand> commands(DiscordBot bot) {
    return [
      MultiplayerGameCommands(),
    ];
  }

  @override
  List<DiscordConverter<dynamic, dynamic>> converters(DiscordBot bot) {
    return [
      MultiplayerGameConverter(),
    ];
  }
}

final class MultiplayerGameCommands extends TopLevelParentCommand {
  @override
  TopLevelCommandInfo get info => .new(name: "games", description: "Start, leave, and manage games.");

  @override
  CommandData build(BuildContext context) {
    return buildCommand(context, commandOptions);
  }

  @Subcommand("start", "Start a game.")
  void start(
    DiscordContext context,
    @StringOption("game", "The game to start.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    final game = manager.game;
    final owner = manager.owner;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    if (game.players.length < game.info.minPlayers) {
      return await context.respond(.new(
        content: "This game doesn't have enough players yet! You need **${game.info.minPlayers}-${game.info.maxPlayers}**, but have **${game.players.length}**.",
      ));
    }

    game.started = true;

    await context.respond(.new(
      content: "Game started!",
    ));

    game.onGameStart(.new(
      bot: context.bot,
      client: context.client,
      manager: manager,
      publicChannel: context.channel,
    ));
  }

  @Subcommand("stop", "Stop a game before it's started.")
  void stop(
    DiscordContext context,
    @StringOption("game", "The game to stop.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    final game = manager.game;
    final owner = manager.owner;
    final code = manager.code;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    if (game.stopped) {
      return await context.respond(.new(
        content: "This game has already been stopped.",
      ));
    }

    if (game.started) {
      return await context.respond(.new(
        content: "This game has already been started.\nUse the `force-stop` command to force-stop it.",
      ));
    }

    await context.acknowledge();
    await game.onGameStop();

    await context.respond(.new(
      content: "Game stopped.",
    ));
  }

  @Subcommand("force-stop", "Force-stop a game.")
  void forceStop(
    DiscordContext context,
    @StringOption("game", "The game to force-stop.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    final game = manager.game;
    final owner = manager.owner;
    final code = manager.code;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    if (game.stopped) {
      return await context.respond(.new(
        content: "This game has already been stopped.",
      ));
    }

    if (!game.started) {
      return await context.respond(.new(
        content: "This game has not been started.\nUse the `stop` command to stop it.",
      ));
    }

    await context.acknowledge();
    await game.onGameForceStop();

    await context.respond(.new(
      content: "Game force-stopped.",
    ));
  }

  @Subcommand("join", "Join a game before it's started.")
  void join(
    DiscordContext context,
    @StringOption("game", "The game to join.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    if (context.bot.games.allGames.any((x) => x.game.hasPlayer(context.userId))) {
      return context.respond(.new(
        content: "You're already in a game! You can't make another one...",
      ));
    }

    final game = manager.game;
    final code = manager.code;

    if (game.started) {
      return await context.respond(.new(
        content: "This game has already been started.",
      ));
    }

    await context.acknowledge();

    late DmChannel dms;
    late Message message;

    try {
      dms = await context.client.users.createDm(context.userId);

      message = await dms.sendMessage(.new(
        content: "Joining game `$code`...",
      ));
    } catch (e) {
      Logger.warn("Games", "Couldn't DM user ${context.userId}: $e");
      return await context.respond(.new(content: "I couldn't DM you! :("));
    }

    final player = GameRealPlayer(user: context.user, channel: dms);
    final e = await game.onPlayerJoin(player);

    if (e != null) {
      await tryCatchA(() async {
        await message.edit(.new(
          content: "You couldn't join that game...\n$e",
        ));
      });

      return await context.respond(.new(
        content: "You couldn't join that game...\n$e",
      ));
    }

    await tryCatchA(() async {
      await message.edit(.new(
        content: "**You have joined the game!**",
      ));
    });

    await game.tryMessageAllPlayers(
      (_) => .new(
        content: "*${player.name}* has joined the game!",
        allowedMentions: .new(),
      ),
    );

    await context.respond(.new(
      content: "${context.user.toMention()} has joined the game!",
    ));
  }

  @Subcommand("leave", "Leave a game.")
  void leave(
    DiscordContext context,
    @StringOption("game", "The game to leave.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    final game = manager.game;

    if (game.stopped) {
      return await context.respond(.new(
        content: "This game has already been stopped.",
      ));
    }

    final player = game.getPlayerById(context.userId);

    if (player == null) {
      return await context.respond(.new(
        content: "You're not in this game...",
      ));
    }

    await context.acknowledge();

    if (game.started) {
      await game.onPlayerLeaveUnexpected(player, PlayerForceLeaveException(context.user));
    } else {
      await game.onPlayerLeave(player);
    }

    await game.tryMessageAllPlayers(
      (_) => .new(
        content: "*${player.name}* has left the game.",
        allowedMentions: .new(),
      ),
    );

    await context.respond(.new(
      content: "${context.user.toMention()} has left the game.",
    ));
  }

  @Subcommand("add-bot", "Add a bot to a game!")
  void addBot(
    DiscordContext context,
    @StringOption("game", "The game to add a bot to.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
  ) async {
    final game = manager.game;
    final owner = manager.owner;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    if (game.started) {
      return await context.respond(.new(
        content: "This game has already been started.",
      ));
    }

    String makeId((int first, int second) name) {
      return [name.$1, name.$2].join("-");
    }

    String makeName((int first, int last) name) {
      return [
        firstNames[name.$1],
        lastNames[name.$2],
        Random().nextInt(9000) + 1000,
      ].join("");
    }

    (int first, int second) generateName() {
      final random = Random();
      return (random.nextInt(firstNames.length), random.nextInt(lastNames.length));
    }

    (int first, int second)? findName({int tries = 100}) {
      for (int i = 0; i < tries; i++) {
        final name = generateName();
        if (game.players.whereType<GameBotPlayer>().any((x) => x.id == makeId(name))) continue;
        return name;
      }

      return null;
    }

    await context.acknowledge();
    final name = findName();

    if (name == null) {
      return await context.respond(.new(
        content: "We couldn't generate a name for the bot!",
      ));
    }

    final player = GameBotPlayer(name: makeName(name), id: makeId(name));
    final e = await game.onBotJoin(player);

    if (e != null) {
      return await context.respond(.new(
        content: "The bot couldn't join that game...\n$e",
      ));
    }

    await game.tryMessageAllPlayers(
      (_) => .new(
        content: "*${player.name}* has joined the game!",
        allowedMentions: .new(),
      ),
    );

    await context.respond(.new(
      content: "**${player.name}** has joined the game!",
    ));
  }

  @Subcommand("remove-bot", "Remove a bot from a game...")
  void removeBot(
    DiscordContext context,
    @StringOption("game", "The game to remove a bot from.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
    @StringOption("name", "The name of the bot.") String name,
  ) async {
    final game = manager.game;
    final owner = manager.owner;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    if (game.started) {
      return await context.respond(.new(
        content: "This game has already been started.",
      ));
    }

    name = name.toLowerCase();
    final bot = game.players.whereType<GameBotPlayer>().firstWhereOrNull((x) => x.name.toLowerCase() == name);

    if (bot == null) {
      return await context.respond(.new(
        content: "We couldn't find a bot with that name.",
      ));
    }

    await context.acknowledge();
    await game.onBotLeave(bot);

    await game.tryMessageAllPlayers(
      (_) => .new(
        content: "*${bot.name}* has left the game.",
        allowedMentions: .new(),
      ),
    );

    await context.respond(.new(
      content: "**${bot.name}** has left the game.",
    ));
  }

  @Subcommand("kick", "Force-remove a player from a game...")
  void kick(
    DiscordContext context,
    @StringOption("game", "The game to remove a bot from.", autocomplete: Autocomplete<MultiplayerGameAutocomplete>()) MultiplayerGameManager manager,
    @StringOption("id", "User ID of the player.") String id,
  ) async {
    final game = manager.game;
    final owner = manager.owner;

    if (context.userId != owner.id) {
      return await context.respond(.new(
        content: "You're not the owner of this game!",
      ));
    }

    id = id.toLowerCase();
    final player = game.players.whereType<GameRealPlayer>().firstWhereOrNull((x) => x.id == id || x.name.toLowerCase() == id);

    if (player == null) {
      return await context.respond(.new(
        content: "This player isn't in the game!",
      ));
    }

    await context.acknowledge();

    if (game.started) {
      await game.onPlayerLeaveUnexpected(player, PlayerKickException(player.user));
    } else {
      await game.onPlayerLeave(player, kicked: true);
    }

    await context.respond(.new(
      content: "Kicked player *${player.name}*.",
    ));
  }
}

final class MultiplayerGameAutocomplete extends AutocompleteHandler<String> {
  @override
  FutureOr<List<CommandOptionChoiceBuilder<String>>?> handle(AutocompleteContext<String> context) {
    final value = context.value.trim().toLowerCase();

    return context.bot.games.registry.entriesAsRecords.where((x) {
      return !x.$3.private && (value.isEmpty || x.$2.toLowerCase().contains(value));
    }).mapToList((x) {
      final (_, code, manager) = x;

      return .new(
        name: "$code: ${manager.game.info.name}, ${manager.game.players.length}/${manager.game.info.maxPlayers ?? "infinite"} players",
        value: code,
      );
    });
  }
}

final class MultiplayerGameConverter extends DiscordConverter<String, MultiplayerGameManager> {
  @override
  FutureOr<MultiplayerGameManager<MultiplayerGame>> convert(DiscordContext context, ResolvedData? resolved, String value) {
    return context.bot.games.lookup(value.trim()) ?? (throw ExpectedUserFacingException("Invalid game code: `$value`"));
  }
}
