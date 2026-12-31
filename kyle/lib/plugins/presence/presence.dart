import 'dart:async';

import 'package:discord/discord.dart';

part 'presence.g.dart';

final Map<String, ActivityType> statuses = {
  "Holding down the server": .game,
  "Watching for misbehavior": .watching,
  "On my best behavior": .game,
  "Having a good day :)": .game,
  "Looking out for invaders": .listening,
  "Having fun with Dart": .game,
  "Finding secret channels": .watching,
  "Hoping to see some cool channels": .watching,
  "Fighting against the bad guys": .competing,
  "Playing Discord bot simulator": .game,
  "On a date": .competing,
  "Just missed trash day again": .watching,
  "Holding my code together": .competing,
  "Waiting for something to happen": .watching,
  "Still mourning the Pirate Token": .watching,
  "Reading a book for the first time ever": .watching,
};

void updatePresence(DiscordBot bot, NyxxGateway client) {
  final settings = PresenceSettings(bot.store);
  final text = settings.overrideText.get();

  if (text != null) {
    final type = settings.overrideType.get().activity;
    Logger.print("Presence", "Setting presence to: $text (${type.value}) (overridden)");

    client.updatePresence(.new(
      since: .now(),
      status: .online,
      isAfk: false,
      activities: [
        .new(
          name: text,
          type: type,
        ),
      ],
    ));

    return;
  }

  final status = statuses.entries.random();
  Logger.print("Presence", "Setting presence to: ${status.key} (${status.value.value})");

  client.updatePresence(.new(
    since: .now(),
    status: .online,
    isAfk: false,
    activities: [
      .new(
        name: [
          status.key,
          if (bot.dev) "(dev)",
        ].join(" "),
        type: status.value,
      ),
    ],
  ));
}

final class PresencePlugin extends DiscordPlugin {
  @override
  DiscordPluginInfo get info => .new("presence");

  @override
  List<TopLevelCommand> commands(DiscordBot bot) {
    return [
      PresenceCommand(),
    ];
  }

  @override
  void onReady(DiscordBot bot) {
    bot.clients.run((client) {
      Timer.periodic(.new(hours: 1), (_) async {
        updatePresence(bot, client);
      });

      updatePresence(bot, client);
    });
  }
}

final class PresenceCommand extends TopLevelParentCommand {
  @override
  TopLevelCommandInfo get info => .new(name: "presence", description: "Set and reset the bot's presence.");

  @override
  CommandData build(BuildContext context) {
    return buildCommand(context, commandOptions);
  }

  @Subcommand("refresh", "Refresh the bot's presence.", permissionsRequired: .owner)
  void refresh(DiscordContext context) async {
    updatePresence(context.bot, context.client);

    await context.respond(.new(
      content: "Presence updated.",
    ));
  }

  @Subcommand("clear-override", "Clear any overrides the bot's presence.", permissionsRequired: .owner)
  void clearOverride(DiscordContext context) async {
    final settings = PresenceSettings(context.store);
    settings.overrideText.delete();
    updatePresence(context.bot, context.client);

    await context.respond(.new(
      content: "Overrides cleared and presence updated.",
    ));
  }

  @Subcommand("set-override", "Set an override for the bot's presence.", permissionsRequired: .owner)
  void setOverride(
    DiscordContext context,
    @StringOption("text", "The text of the status.", minLength: 1, maxLength: 128) String text,
    @EnumOption<PresenceType>("type", "The type of the activity.", nameField: "pretty") PresenceType type,
  ) async {
    final settings = PresenceSettings(context.store);

    settings.overrideText.set(text);
    settings.overrideType.set(type);

    updatePresence(context.bot, context.client);

    await context.respond(.new(
      content: "Overrides cleared and presence updated.",
    ));
  }
}

enum PresenceType {
  competing(.competing, "Competing"),
  game(.game, "Game"),
  listening(.listening, "Listening"),
  watching(.watching, "Watching"),
  ;

  final String pretty;
  final ActivityType activity;

  const new(this.activity, this.pretty);
}

final class PresenceSettings extends BotSettings {
  new(super.store);

  SettingsObject<String> get overrideText => .new(this, "presenceOverrideText");
  SettingsObjectNotNull<PresenceType> get overrideType => .new(this, "presenceOverrideType", () => .game, encodeFunction: (x) => x.activity.value, decodeFunction: (x) => .values.firstWhere((y) => y.activity.value == x));
}
