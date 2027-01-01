import 'dart:async';
import 'dart:math';

import 'package:async/async.dart';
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
  MultiplayerGameInfo get info => .new(id: "blackjack", name: "Blackjack", description: "Classic blackjack!", minPlayers: 1, maxPlayers: 50);

  CancelableOperation? waiting;

  @override
  Future<void> onGameStart(GameContext context) async {
    final Map<GameBotPlayer, BotPersonality> personalities = {
      for (final bot in players.whereType<GameBotPlayer>()) bot: .values.random(),
    };

    final Map<GamePlayer, int> scores = {};
    int round = 1;

    await tryMessageAllPlayers(
      (_) => .new(
        embeds: [
          .new(
            color: Colors.orange,
            description: "Starting game...",
          ),
        ],
      ),
    );

    final publicMessage = await context.publicChannel.sendMessage(.new(
      embeds: [
        .new(
          color: Colors.orange,
          description: "Starting game...",
        ),
      ],
    ));

    if (shouldHalt) return;

    Future<void> updatePublicMessage([List<EmbedFieldBuilder>? fields]) async {
      await tryCatchA(() async {
        await publicMessage.edit(.new(
          embeds: [
            .new(
              color: Colors.orange,
              title: "Blackjack: ${context.manager.code}",
              fields: [
                .new(name: "Details", value: "Round **$round/$rounds**\n**${players.length}** players", isInline: false),
                .new(name: "Scores", value: players.map((player) {
                  return "- *${player.name}*: **${scores[player] ?? 0}**";
                }).join("\n").maxLength(1024, ellipsis: true), isInline: false),
                ...?fields,
              ],
            ),
          ],
        ));
      });
    }

    for (round = 1; round <= rounds; round++) {
      await Future.delayed(.new(seconds: 5));
      if (shouldHalt) return;

      final allCards = generateCards(decks: ((players.length + 1) / 3).ceil());
      final Map<GamePlayer, int?> roundScores = {};
      final List<GamePlayer> blackjackIn2 = [];

      Card nextCard() {
        final card = allCards.random();
        allCards.remove(card);
        return card;
      }

      for (final player in players.shuffled()) {
        if (!players.contains(player)) continue;
        final List<Card> cards = [nextCard()];
        bool? hit;

        await updatePublicMessage([
          .new(name: "Turn", value: "It's *${player.name}*'s turn!", isInline: false),
        ]);

        if (shouldHalt) return;

        if (player is GameRealPlayer) {
          while (true) {
            Future<void> messageAllForTurn() async {
              await tryMessageAllPlayers(
                (x) => .new(
                  embeds: [
                    .new(
                      color: Colors.purple,
                      description: "# It's *${player.name}*'s turn!\n\nRound **$round/$rounds**\nThey have **${cards.length}** card${cards.length != 1 ? "s" : ""}.",
                    ),
                  ],
                  allowedMentions: .new(),
                ),
                except: [player],
              );
            }

            hit = null;
            await messageAllForTurn();

            final possibleScores = getAllScores(cards: cards);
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
            if (shouldHalt) return;

            final subscription = onPlayerLeaveUnexpectedStream.stream.listen((x) {
              if (x.$1 != player) return;
              Logger.print("Blackjack", "Cleaning up on operation ${waiting.runtimeType} for player ${x.$1.name} (${x.$1.id})...");
              waiting?.cancel();
            });

            final completer = Completer<void>();

            final click = context.client.onMessageComponentInteraction.where((e) {
              final i = e.interaction;

              return i.channelId == player.channel.id && (i.user?.id ?? i.member?.id) == player.user.id && (i.data.customId == "${tag}hit" || i.data.customId == "${tag}stay");
            }).listen(null);

            click.onData((e) async {
              if (completer.isCompleted) return;
              hit = e.interaction.data.customId == "${tag}hit";
              completer.complete();

              await tryCatchA(() async {
                await e.interaction.respond(
                  MessageUpdateBuilder(components: []),
                  updateMessage: true,
                );
              });
            });

            try {
              waiting = .fromFuture(completer.future);
              await waiting?.valueOrCancellation().timeout(.new(minutes: 3));
            } on TimeoutException catch (_) {} finally {
              await click.cancel();
            }

            subscription.cancel();
            if (shouldHalt) return;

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
                  .new(name: "Turn", value: "*${player.name}* busted!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                if (shouldHalt) return;
                break;
              } else if (possibleScores.contains(21)) {
                roundScores[player] = 21;

                await tryMessagePlayer(player, .new(
                  embeds: [
                    .new(
                      color: Colors.green,
                      description: "# You got a blackjack!\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**",
                    ),
                    if (possibleScores.length == 2) .new(
                      color: Colors.green,
                      description: "Because you got a blackjack in 2 cards, you will get **2** points if you win this round!",
                    ),
                  ],
                ));

                if (possibleScores.length == 2) {
                  blackjackIn2.add(player);
                  await messageAllForTurn();
                  await Future.delayed(.new(milliseconds: Random().nextInt(1500) + 1000));
                }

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
                  .new(name: "Turn", value: "*${player.name}* stayed.", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                if (shouldHalt) return;
                break;
              }
            } else if (hit == false) {
              roundScores[player] = possibleScores.first;

              await tryMessagePlayer(player, .new(
                embeds: [
                  .new(
                    color: Colors.blue,
                    description: "# You stayed with **${possibleScores.first}**.\nYour cards: **${cards.map((x) => x.symbol).join(", ")}**",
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
                .new(name: "Turn", value: "*${player.name}* stayed.", isInline: false),
              ]);

              await Future.delayed(.new(seconds: 2));
              if (shouldHalt) return;
              break;
            } else {
              onPlayerLeaveUnexpected(player, PlayerTimeoutException(player.user));
              if (shouldHalt) return;
              break;
            }
          }
        } else if (player is GameBotPlayer) {
          final personality = personalities[player]!;

          while (true) {
            final possibleScores = getAllScores(cards: cards);

            await tryMessageAllPlayers(
              (x) => .new(
                embeds: [
                  .new(
                    color: Colors.purple,
                    description: "# It's *${player.name}*'s turn!\n\nRound **$round/$rounds**\nThey have **${cards.length}** card${cards.length != 1 ? "s" : ""}.",
                  ),
                ],
                allowedMentions: .new(),
              ),
              except: [player],
            );

            await Future.delayed(.new(seconds: 2));
            if (shouldHalt) return;

            hit = switch (personality) {
              .safe => possibleScores.first < 15,
              .medium => possibleScores.first < 17,
              .risky => possibleScores.first < 19,
            };

            if (hit == true) {
              cards.add(nextCard());
              final possibleScores = getAllScores(cards: cards);

              if (possibleScores.isEmpty) {
                roundScores[player] = null;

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
                  .new(name: "Turn", value: "*${player.name}* busted!", isInline: false),
                ]);

                await Future.delayed(.new(seconds: 2));
                if (shouldHalt) return;
                break;
              }
            } else {
              roundScores[player] = possibleScores.first;
              if (possibleScores.first == 21 && possibleScores.length == 2) blackjackIn2.add(player);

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
                .new(name: "Turn", value: "*${player.name}* stayed.", isInline: false),
              ]);

              if (possibleScores.contains(21)) {}

              await Future.delayed(.new(seconds: 2));
              if (shouldHalt) return;
              break;
            }
          }
        }
      }

      if (shouldHalt) return;
      final hand = [nextCard()];
      int? dealerScore;
      await Future.delayed(.new(seconds: 2));

      await tryMessageAllPlayers(
        (player) => .new(
          embeds: [
            .new(
              color: Colors.blue,
              description: "# Round $round/$rounds Scores\n\n${roundScores.mapTo((player, score) {
                return "- *${player.name}*: **${score ?? "Busted"}${blackjackIn2.contains(player) ? "\\*" : ""}**";
              }).join("\n")}",
            ),
          ],
        ),
      );

      if (shouldHalt) return;

      while (true) {
        await Future.delayed(.new(seconds: 2));
        final scores = getAllScores(cards: hand);

        await tryMessageAllPlayers(
          (player) => .new(
            embeds: [
              .new(
                color: Colors.purple,
                description: "# It's the dealer's turn!\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**",
              ),
            ],
          ),
        );

        await updatePublicMessage([
          .new(name: "Turn", value: "**It's the dealer's turn!**\n\nCards: **${hand.map((x) => x.symbol).join(", ")}**\nPossible scores: **${scores.join(", ")}**", isInline: false),
          .new(name: "Round $round/$rounds Scores", value: roundScores.mapTo((player, score) {
            return "- *${player.name}*: **${score ?? "Busted"}${blackjackIn2.contains(player) ? "\\*" : ""}**";
          }).join("\n"), isInline: false),
        ]);

        await Future.delayed(.new(seconds: 2));
        if (shouldHalt) return;
        final pass = !isSoft17(hand) && scores.first >= 17;

        if (pass) {
          await tryMessageAllPlayers(
            (_) {
              return .new(
                embeds: [
                  .new(
                    color: Colors.blue,
                    description: "# The dealer will stay with ${scores.first}.",
                  ),
                ],
              );
            },
          );

          dealerScore = scores.first;
          if (shouldHalt) return;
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

          await Future.delayed(.new(seconds: 2));
          if (shouldHalt) return;

          if (scores.isEmpty) {
            await tryMessageAllPlayers(
              (_) {
                return .new(
                  embeds: [
                    .new(
                      color: Colors.red,
                      description: "# The dealer got a ${hand.last.symbol} and busted!",
                    ),
                  ],
                );
              },
            );

            if (shouldHalt) return;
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
            if (shouldHalt) return;
            break;
          }
        }
      }

      await Future.delayed(.new(seconds: 2));
      if (shouldHalt) return;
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
        scores[player] = (scores[player] ?? 0) + (blackjackIn2.contains(player) ? 2 : 1);
      }

      final totalScoresText = players.sorted((a, b) {
        return (scores[b] ?? 0).compareTo(scores[a] ?? 0);
      }).map((player) {
        final winner = winners.contains(player);
        final score = scores[player] ?? 0;

        return "- *${player.name}*${winner ? " (**+${blackjackIn2.contains(player) ? 2 : 1}**)" : ""}: **$score**";
      }).join("\n");

      final roundScoresText = "- Dealer: **${dealerScore ?? "Busted"}**\n${roundScores.mapTo((player, score) {
        return "- *${player.name}*: **${score ?? "Busted"}${blackjackIn2.contains(player) ? "\\*" : ""}**";
      }).join("\n")}";

      final winnersText = winners.isEmpty ? "There were no winners." : """
        **${winners.map((x) => "*${x.name}*").join(", ")}**
      """.trim();

      await tryMessageAllPlayers(
        (player) => .new(
          embeds: [
            .new(
              color: Colors.blue,
              description: "## Round $round/$rounds Scores\n\n$roundScoresText\n\n## Round Winners\n$winnersText\n\n## Total Scores\n\n$totalScoresText",
            ),
          ],
        ),
      );

      await updatePublicMessage([
        .new(name: "Round $round/$rounds Scores", value: roundScoresText, isInline: false),
        .new(name: "Round $round/$rounds Winners", value: winnersText, isInline: false),
      ]);

      if (shouldHalt) return;
    }

    final sorted = players.sorted((a, b) {
      return (scores[b] ?? 0).compareTo(scores[a] ?? 0);
    });

    final List<GamePlayer> winners = .from(sorted);
    final topScore = scores[winners.first];

    if (topScore != null) {
      winners.removeWhere((x) {
        final score = scores[x] ?? 0;
        return score <= 0 || score < topScore;
      });
    } else {
      winners.clear();
    }

    final totalScoresText = sorted.map((player) {
      final score = scores[player] ?? 0;
      return "- *${player.name}*: **$score** ${topScore != null && score >= topScore ? ":star:" : ""}".trim();
    }).join("\n");

    final winnersText = "**${winners.nullIfEmpty?.map((x) => "*${x.name}*").join(", ") ?? "There were no winners!"}**";

    await tryMessageAllPlayers(
      (player) => .new(
        embeds: [
          .new(
            color: Colors.green,
            description: """
# The game is over!
Thanks for playing!
Total rounds: **$rounds**

## Total Scores
$totalScoresText

## Winners
$winnersText
            """.trim(),
          ),
        ],
      ),
    );

    await updatePublicMessage([
      .new(name: "The game is over!", value: "Thanks for playing!\nTotal rounds: **$rounds**", isInline: false),
      .new(name: "Winners", value: winnersText, isInline: false),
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
    if (!players.contains(player)) return;
    await super.onPlayerLeaveUnexpected(player, error);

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

    try {
      await player.channel.sendMessage(.new(
        embeds: [
          .new(
            color: Colors.red,
            description: error.personalMessage,
          ),
        ],
      ));
    } catch (_) {}
  }

  @override
  Future<void> onGameForceStop() {
    return super.onGameForceStop();
  }
}
