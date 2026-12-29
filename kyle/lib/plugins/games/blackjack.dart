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
  MultiplayerGameInfo get info => .new(id: "blackjack", name: "Blackjack", description: "Classic blackjack!", minPlayers: 1);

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
      final allCards = generateCards(decks: ((players.length + 1) / 3).ceil());
      final Map<GamePlayer, int?> roundScores = {};

      Card nextCard() {
        final card = allCards.random();
        allCards.remove(card);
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
                ActionRowBuilder(components: [
                  ButtonBuilder.primary(customId: "${tag}hit", label: "Hit"),
                  ButtonBuilder.secondary(customId: "${tag}stay", label: "Stay with ${possibleScores.first}"),
                ]),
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

                await tryMessageAllPlayers(
                  (_) {
                    return .new(
                      embeds: [
                        .new(
                          color: Colors.red,
                          description: "# *${player.name}* busted!",
                        ),
                      ],
                    );
                  },
                  except: [player],
                );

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

                await tryMessageAllPlayers(
                  (_) {
                    return .new(
                      embeds: [
                        .new(
                          color: Colors.green,
                          description: "# *${player.name}* got a blackjack!",
                        ),
                      ],
                    );
                  },
                  except: [player],
                );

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

              await tryMessageAllPlayers(
                (_) {
                  return .new(
                    embeds: [
                      .new(
                        color: Colors.blue,
                        description: "# *${player.name}* stayed.",
                      ),
                    ],
                  );
                },
                except: [player],
              );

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

      final hand = [nextCard()];
      int? dealerScore;

      EmbedFieldBuilder buildDealerField() {
        final scores = getAllScores(cards: hand);

        return .new(name: "Turn", value: "# It's the dealer's turn!\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**", isInline: false);
      }

      while (true) {
        await Future.delayed(.new(seconds: 2));
        final scores = getAllScores(cards: hand);

        await tryMessageAllPlayers(
          (player) => .new(
            embeds: [
              .new(
                color: Colors.blue,
                description: "# It's the dealer's turn!\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**",
              ),
            ],
          ),
        );

        await updatePublicMessage([
          buildDealerField(),
          .new(name: "Scores", value: "## Round $round/$rounds Scores\n\n${roundScores.mapTo((player, score) {
            return "- *${player.name}*: **${score ?? "Busted"}**";
          }).join("\n")}", isInline: false),
        ]);

        await Future.delayed(.new(seconds: 2));
        final pass = !isSoft17(hand) && scores.first >= 17;

        if (pass) {
          await tryMessageAllPlayers(
            (_) {
              return .new(
                embeds: [
                  .new(
                    color: Colors.blue,
                    description: "# The dealer stayed with a **${scores.first}**.",
                  ),
                ],
              );
            },
          );

          dealerScore = scores.first;
          break;
        } else {
          await tryMessageAllPlayers(
            (_) {
              return .new(
                embeds: [
                  .new(
                    color: Colors.orange,
                    description: "# The dealer will hit...",
                  ),
                ],
              );
            },
          );

          hand.add(nextCard());
          final scores = getAllScores(cards: hand);

          if (scores.isEmpty) {
            await tryMessageAllPlayers(
              (_) {
                return .new(
                  embeds: [
                    .new(
                      color: Colors.red,
                      description: "# The dealer busted!",
                    ),
                  ],
                );
              },
            );

            break;
          } else if (scores.first == 21) {
            await tryMessageAllPlayers(
              (_) {
                return .new(
                  embeds: [
                    .new(
                      color: Colors.green,
                      description: "# The dealer got a blackjack!",
                    ),
                  ],
                );
              },
            );

            dealerScore = 21;
            break;
          }
        }
      }

      final List<GamePlayer> winners = [];

      for (final player in players) {
        final score = roundScores[player];
        if (score == null) continue;

        if (dealerScore == null) {
          winners.add(player);
        } else if (score > dealerScore) {
          winners.add(player);
        }
      }

      for (final player in winners) {
        scores[player] = (scores[player] ?? 0) + 1;
      }

      final text = """
## Round $round/$rounds Scores

- Dealer: **${dealerScore ?? "Busted"}**
${roundScores.mapTo((player, score) {
  return "- *${player.name}*: **${score ?? "Busted"}**";
}).join("\n")}

${winners.isEmpty ? "There were no winners." : """
**${winners.map((x) => "*${x.name}*").join(", ")}**
""".trim()}

## Total Scores
${players.sorted((a, b) {
  return (scores[b] ?? 0).compareTo(scores[a] ?? 0);
}).map((player) {
  final winner = winners.contains(player);
  final score = scores[player] ?? 0;

  return "- *${player.name}*${winner ? " (**+1**)" : ""}: **$score**";
}).join("\n")}
      """.trim();

      await tryMessageAllPlayers(
        (player) => .new(
          embeds: [
            .new(
              color: Colors.blue,
              description: text.maxLength(2000, ellipsis: true),
            ),
          ],
        ),
      );

      await updatePublicMessage([
        buildDealerField(),
        .new(name: "Scores", value: text.maxLength(1024, ellipsis: true), isInline: false),
      ]);

      await Future.delayed(.new(seconds: 5));
    }

    final text = """
## Total Scores
${players.sorted((a, b) {
  return (scores[b] ?? 0).compareTo(scores[a] ?? 0);
}).map((player) {
  final score = scores[player] ?? 0;
  return "- *${player.name}*: **$score**";
}).join("\n")}
    """.trim();

    await tryMessageAllPlayers(
      (player) => .new(
        embeds: [
          .new(
            color: Colors.green,
            description: text.maxLength(2000, ellipsis: true),
          ),
        ],
      ),
    );

    await updatePublicMessage([
      .new(name: "Scores", value: text.maxLength(1024, ellipsis: true), isInline: false),
    ]);

    gameEnded();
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
