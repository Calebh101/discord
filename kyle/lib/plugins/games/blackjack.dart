import 'dart:async';
import 'dart:math';

import 'package:collection/collection.dart';
import 'package:discord/discord.dart';

enum BotPersonality {
  safe,
  medium,
  risky,
  ;
}

final class BlackjackGame({
  required final int rounds,
}) extends MultiplayerGame {
  @override
  MultiplayerGameInfo get info => throw UnimplementedError();

  @override
  void onGameStart(GameContext context) async {
    final Map<GameBotPlayer, BotPersonality> personalities = {
      for (final bot in players.whereType<GameBotPlayer>()) bot: .values.random(),
    };

    final Map<GamePlayer, int> scores = {};
    int round = 1;

    final publicMessage = await context.publicChannel.sendMessage(.new(
      embeds: [
        .new(
          color: Colors.blue,
          description: "Loading...",
        ),
      ],
    ));

    Future<void> updatePublicMessage([List<EmbedFieldBuilder>? fields]) async {
      await tryCatchA(() async {
        await publicMessage.edit(.new(
          embeds: [
            .new(
              color: Colors.orange,
              title: "Blackjack",
              fields: [
                .new(name: "Details", value: "Round **$round/$rounds**\n**${players.length}** players", isInline: false),
                .new(name: "Scores", value: players.map((player) {
                  return "- *${player.name}*: **${scores[player] ?? "0"}**";
                }).join("\n").maxLength(1024, ellipsis: true), isInline: false),
                ...?fields,
              ],
            ),
          ],
        ));
      });
    }

    for (round = 1; round <= rounds; round++) {
      final cards = generateCards(decks: ((players.length + 1) / 3).ceil());
      final Map<GamePlayer, int?> roundScores = {};

      Card nextCard() {
        final card = cards.random();
        cards.remove(card);
        return card;
      }

      for (final player in players) {
        final List<Card> cards = [nextCard()];
        bool? hit;

        final messages = await tryMessageAllPlayers(
          (x) => .new(
            embeds: [
              .new(
                color: Colors.yellow,
                description: "# It's *${player.name}*'s turn!\n\nRound **$round/$rounds**",
                fields: [
                  .new(name: "Cards", value: "They have **1** card.", isInline: false),
                ],
              ),
            ],
            allowedMentions: .new(),
          ),
          except: [player],
        );

        await updatePublicMessage([
          .new(name: "Turn", value: "# It's *${player.name}*'s turn!", isInline: false),
        ]);

        if (messages == null) return;

        if (player is GameRealPlayer) {
          List<int> possibleScores = getAllScores(cards: cards);

          while (true) {
            final tag = "bj${Random().nextInt(1000000)}";

            final m = await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: Colors.orange,
                  description: "# It's your turn!\n\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**\nYour possible scores: **${possibleScores.join(", ")}**\n\nRound **$round/$rounds**",
                ),
              ],
              components: [
                ButtonBuilder.primary(customId: "${tag}hit", label: "Hit"),
                ButtonBuilder.secondary(customId: "${tag}stay", label: "Stay with ${possibleScores.first}"),
              ],
            ));

            if (m == null) continue;

            try {
              await () async {
                await for (final event in context.client.onMessageComponentInteraction) {
                  final interaction = event.interaction;
                  final id = interaction.data.customId;

                  if (interaction.channelId != player.channel.id) continue;
                  if ((interaction.user?.id ?? interaction.member?.id) != player.user.id) continue;
                  if (!id.startsWith(tag)) continue;

                  hit = switch (id.replaceFirst(tag, "")) {
                    "hit" => true,
                    "stay" => false,
                    _ => null,
                  };

                  if (hit != null) continue;

                  await tryCatchA(() async {
                    final x = await interaction.respond(MessageBuilder(
                      content: "Loading...",
                    ), withResponse: true);

                    await x!.resource!.message!.delete();
                  });
                }
              }().timeout(.new(minutes: 3));
            } on TimeoutException catch (_) {}

            if (hit == true) {
              cards.add(nextCard());
              final possibleScores = getAllScores(cards: cards);

              if (possibleScores.isEmpty) {
                roundScores[player] = null;

                await tryMessagePlayer(player, .new(
                  embeds: [
                    .new(
                      color: Colors.red,
                      description: "# You busted!\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**",
                    ),
                  ],
                ));

                await updatePublicMessage([
                  .new(name: "Turn", value: "# *${player.name}* busted!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                break;
              } else if (possibleScores.contains(21)) {
                roundScores[player] = 21;

                await tryMessagePlayer(player, .new(
                  embeds: [
                    .new(
                      color: Colors.green,
                      description: "# You got a blackjack!\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**",
                    ),
                  ],
                ));

                await updatePublicMessage([
                  .new(name: "Turn", value: "# *${player.name}* got a blackjack!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                break;
              }
            } else if (hit == false) {
              roundScores[player] = possibleScores.first;

              await tryMessagePlayer(player, .new(
                embeds: [
                  .new(
                    color: Colors.blue,
                    description: "# You stayed with a **${possibleScores.first}**.\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**",
                  ),
                ],
              ));

              await updatePublicMessage([
                .new(name: "Turn", value: "# *${player.name}* stayed.", isInline: false),
              ]);

              await Future.delayed(.new(seconds: 2));
              break;
            } else {
              onPlayerLeaveUnexpected(player, PlayerTimeoutException(player.user));
              break;
            }
          }
        } else if (player is GameBotPlayer) {
          final personality = personalities[player]!;
          List<int> possibleScores = getAllScores(cards: cards);

          while (true) {
            hit = switch (personality) {
              .safe => possibleScores.first >= 15,
              .medium => possibleScores.first >= 17,
              .risky => possibleScores.first >= 19,
            };

            if (hit == true) {
              cards.add(nextCard());
              final possibleScores = getAllScores(cards: cards);

              if (possibleScores.isEmpty) {
                roundScores[player] = null;

                await updatePublicMessage([
                  .new(name: "Turn", value: "# *${player.name}* busted!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                break;
              } else if (possibleScores.contains(21)) {
                roundScores[player] = 21;

                await updatePublicMessage([
                  .new(name: "Turn", value: "# *${player.name}* got a blackjack!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                break;
              }
            } else {
              roundScores[player] = possibleScores.first;

              await updatePublicMessage([
                .new(name: "Turn", value: "# *${player.name}* stayed.", isInline: false),
              ]);

              await Future.delayed(.new(seconds: 2));
              break;
            }
          }
        }
      }

      final scoresField = EmbedFieldBuilder(name: "Scores", value: "## Round $round/$rounds Scores\n\n${roundScores.mapTo((player, score) {
        return "- *${player.name}*: **${score ?? "Busted"}**";
      })}", isInline: false);

      final hand = [nextCard()];

      EmbedBuilder buildDealerEmbed() {
        final scores = getAllScores(cards: hand);

        return .new(
          color: Colors.blue,
          description: "# It's the dealer's turn!\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**",
        );
      }

      EmbedFieldBuilder buildDealerField() {
        final scores = getAllScores(cards: hand);

        return .new(name: "Turn", value: "# It's the dealer's turn!\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**", isInline: false);
      }

      final messages = await tryMessageAllPlayers(
        (player) => .new(
          embeds: [
            buildDealerEmbed(),
          ],
        ),
      );

      await updatePublicMessage([buildDealerField(), scoresField]);
      if (messages == null) return;

      Future<void> updateMessages() async {
        for (final message in messages) {
          try {
            await message?.edit(.new(
              embeds: [
                buildDealerEmbed(),
              ],
            ));
          } catch (_) {}
        }
      }

      while (true) {
        // TODO: Dealer hit/pass logic
      }
    }
  }

  static final Map<int, List<int>> values = {
    1: [1, 11],
    2: [2],
    3: [3],
    4: [4],
    5: [5],
    6: [6],
    7: [7],
    8: [8],
    9: [9],
    10: [10],
    11: [10],
    12: [10],
    13: [10],
  };

  List<int> getAllScores({bool includeOver = false, required List<Card> cards}) {
    Set<int> results = {};

    void recurse(int i, int current) {
      if (i == cards.length) {
        results.add(current);
        return;
      }

      final cardValues = values[cards[i].number] ?? [0];
      for (final v in cardValues) recurse(i + 1, current + v);
    }

    recurse(0, 0);
    return results.where((x) => includeOver || x <= 21).toList()..sort((a, b) => b.compareTo(a));
  }

  bool isSoft17(List<Card> cards) {
    if (cards.none((x) => x.number == 1)) return false;
    final scores = getAllScores(cards: cards, includeOver: true);
    return scores.contains(17) && scores.any((s) => s < 17);
  }

  @override
  Future<void> onPlayerLeaveUnexpected(GameRealPlayer player, UnexpectedPlayerLeaveException error) async {
    await tryMessageAllPlayers(
      (x) => .new(
        embeds: [
          .new(
            color: Colors.red,
            description: "*${player.name}* left the game.",
          ),
        ],
        allowedMentions: .new(),
      ),
    );

    return await super.onPlayerLeaveUnexpected(player, error);
  }

  @override
  Future<void> onGameForceStop() {
    return super.onGameForceStop();
  }
}
