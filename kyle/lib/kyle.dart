import 'dart:async';

import 'package:discord/discord.dart';
import 'package:discord/plugins.dart';
import 'package:kyle/plugins/games/plugin.dart';
import 'package:kyle/plugins/jarvis/jarvis.dart';
import 'package:kyle/plugins/math/math.dart';
import 'package:kyle/plugins/memberrole/memberrole.dart';
import 'package:kyle/plugins/modlog_events.dart';
import 'package:kyle/plugins/mrbeast/mrbeast.dart';
import 'package:kyle/plugins/purge/purge.dart';
import 'package:kyle/plugins/quote/quote.dart';
import 'package:kyle/plugins/reminders/reminders.dart';
import 'package:kyle/plugins/roleselector/roleselector.dart';
import 'package:kyle/plugins/stickyrole/stickyrole.dart';
import 'package:kyle/plugins/tags/tags.dart';
import 'package:kyle/plugins/welcome/welcome.dart';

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
};

final class Kyle extends DiscordBot {
  new({super.dev});

  @override String get dbFilePath => "data.db";
  @override String get tokenFilePath => "tokens.json";

  @override
  List<DiscordPlugin> get plugins => [
    CorePlugin(),
    ModlogPlugin(),
    StatusPlugin(),

    ModlogEventsPlugin(),
    PurgePlugin(),
    TagsPlugin(),
    RemindersPlugin(),
    QuotePlugin(),
    MemberRolePlugin(),
    StickyRolePlugin(),
    WelcomePlugin(),
    RoleSelectorPlugin(),
    MathPlugin(),
    JarvisPlugin(),
    MrBeastPlugin(),
    KyleGamesPlugin(),
  ];

  @override
  Future<NyxxGateway> onCreateClient(String token) async {
    return await Nyxx.connectGateway(
      token,
      GatewayIntents.all,
      options: .new(
        plugins: nyxxPlugins,
      ),
    );
  }

  static String formatLatency(Duration latency) {
    return "${(latency.inMicroseconds / Duration.microsecondsPerMillisecond).toStringAsFixed(3)}ms";
  }

  @override
  FutureOr<void> onReady() {
    clients.run((client) async {
      client.onMessageCreate.listen((event) async {
        final message = event.message;
        final author = message.author;

        if (author is! User) return;
        if (author.id == client.user.id) return;

        try {
          if (message.content.trim() == client.user.toMention()) {
            final latency = client.httpHandler.latency;
            final realLatency = client.httpHandler.realLatency;

            await message.channel.sendMessage(.new(
              content: "${[
                "Hello!",
                "Hey there!",
                "Hi!",
                "Ow",
                "Pong!",
                "Whoa",
                "Who goes there??",
                "Hmmm?",
                "You called?",
                "AGHGHGHGHGHGHGHHG",
              ].random()}\n-# Latency: ${formatLatency(latency)} / ${formatLatency(realLatency)}",
              referencedMessage: .reply(messageId: message.id),
            ));
          } else if (message.content.contains(client.user.toMention())) {
            await message.react(.new(name: "👍", id: null));
          }
        } catch (_) {}
      });

      void updatePresence() {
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
                if (dev) "(dev)",
              ].join(" "),
              type: status.value,
            ),
          ],
        ));
      }

      Timer.periodic(.new(hours: 1), (_) async {
        updatePresence();
      });

      updatePresence();

      if (!dev) {
        await alertOwners(client, store, .new(
          title: "I'm back alive!",
          description: [
            "You'll never escape me...",
            "Hehehe...",
            "Well, well, well.",
          ].random(),
          color: Colors.green,
        ));
      }
    });
  }
}

Future<List<Member>> getAllMembers(PartialGuild guild, {int limitPer = 1000}) async {
  final List<Member> result = [];

  while (true) {
    try {
      final members = await guild.members.list(limit: limitPer, after: result.lastOrNull?.id);
      if (members.isEmpty) break;

      result.addAll(members);
      if (members.length < limitPer) break;
    } catch (e) {
      Logger.warn("getAllMembers", "Error listing members for guild ${guild.id}: $e (${result.length} existing)");
      break;
    }
  }

  return result;
}

Future<List<UserGuild>> listAllGuilds(NyxxGateway client) async {
  final List<UserGuild> guilds = [];

  while (true) {
    try {
      final results = await client.listGuilds(limit: 200, after: guilds.lastOrNull?.id);
      if (results.isEmpty) break;

      guilds.addAll(results);
      if (results.length < 200) break;
    } catch (e) {
      Logger.warn("Guilds", "Error listing guilds for client ${client.user.id}: $e (${guilds.length} existing)");
      break;
    }
  }

  return guilds;
}

Future<List<Message>> getAllMessages(PartialTextChannel guild, {required int limit, int limitPer = 100}) async {
  final List<Message> result = [];

  while (true) {
    try {
      final messages = await guild.messages.fetchMany(limit: limitPer, after: result.lastOrNull?.id);
      if (messages.isEmpty) break;
      result.addAll(messages);

      if (messages.length < limitPer) break;
      if (result.length >= limit) break;
    } catch (e) {
      Logger.warn("getAllMessages", "Error listing members for guild ${guild.id}: $e (${result.length} existing)");
      break;
    }
  }

  if (result.length > limit) return result.sublist(0, limit);
  return result;
}
