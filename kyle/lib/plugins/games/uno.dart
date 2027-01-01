import 'dart:async';
import 'dart:math';

import 'package:async/async.dart';
import 'package:collection/collection.dart';
import 'package:discord/discord.dart';

final systemColor = Colors.purple;
final wildColor = Colors.aqua;
final alertColor = Colors.orange;

enum UnoCardType {
  number("number"),
  wild("wild"),
  skip("skip"),
  reverse("reverse"),
  draw2("draw 2"),
  wildDraw4("wild draw 4"),
  ;

  final String pretty;
  const new(this.pretty);
}

enum UnoColor {
  red("red", "🟥", Colors.red),
  yellow("yellow", "🟨", Colors.newYellow),
  green("green", "🟩", Colors.green),
  blue("blue", "🟦", Colors.blue),
  ;

  final String pretty;
  final DiscordColor discordColor;
  final String emoji;

  const new(this.pretty, this.emoji, this.discordColor);
}

final class UnoCard({
  required final UnoCardType type,
  final int? number,
  final UnoColor? color,
}) {
  UnoColor? decidedColor;

  bool get isAction => type == .draw2 || type == .reverse || type == .skip;
  bool get isNumber => type == .number;
  bool get isWild => type == .wild || type == .wildDraw4;
  bool get isDraw => type == .draw2 || type == .wildDraw4;

  @override
  bool operator ==(Object other) {
    return other is UnoCard && other.type == type && other.number == number && other.color == color;
  }

  @override
  int get hashCode => type.index ^ (number ?? 11) ^ (color?.index ?? 11);

  bool canBePlayedOn(UnoCard other) {
    if (isWild) return true;
    if (number != null && other.number == number) return true;
    if (color != null && other.color == color) return true;
    if (other.isWild && color == other.decidedColor) return true;
    if (isAction && other.type == type) return true;
    return false;
  }

  @override
  String toString() {
    return [
      ?color?.pretty,
      if (type != .number) type.pretty,
      ?number,
    ].join(" ");
  }

  String serialize() {
    return [type.index, color?.index ?? "x", number ?? "x"].join("-");
  }

  factory deserialize(String input) {
    final pieces = input.split("-");
    final number = int.tryParse(pieces[2]);

    final typeIndex = int.parse(pieces[0]);
    final type = UnoCardType.values.firstWhere((x) => x.index == typeIndex);

    final colorIndex = int.tryParse(pieces[1]);
    final color = colorIndex != null ? UnoColor.values.firstWhere((x) => x.index == colorIndex) : null;

    return .new(type: type, number: number, color: color);
  }
}

final class UnoDeck{
  static const List<UnoColor> colors = UnoColor.values;

  late UnoCard topCard;

  final List<UnoCard> cards;
  final List<UnoCard> discard = [];

  final List<void Function(bool newDeck)> onShuffleCallbacks = [];

  new(this.cards) {
    topCard = draw();
    while (topCard.number == null) topCard = draw();
  }

  factory generate([int decks = 1]) {
    return .new(generateCards(decks));
  }

  static List<UnoCard> generateCards([int decks = 1]) {
    final List<UnoCard> cards = [];

    void add(int count, UnoCard card) {
      cards.addAll(List.filled(count, card));
    }

    for (int deck = 0; deck < decks; deck++) {
      for (int number = 0; number <= 9; number++) {
        for (final color in colors) {
          add(number == 0 ? 1 : 2, .new(type: .number, color: color, number: number));
        }
      }

      for (final UnoCardType action in [.draw2, .reverse, .skip]) {
        for (final color in colors) {
          add(2, .new(type: action, color: color));
        }
      }

      add(4, .new(type: .wild));
      add(4, .new(type: .wildDraw4));
    }

    return cards;
  }

  void onShuffle(void Function(bool newDeck) callback) {
    onShuffleCallbacks.add(callback);
  }

  void shuffle() {
    if (discard.isEmpty) {
      cards.addAll(generateCards());

      for (final callback in onShuffleCallbacks) {
        callback.call(true);
      }
    } else {
      cards.addAll(discard.shuffled());
      discard.clear();

      for (final callback in onShuffleCallbacks) {
        callback.call(false);
      }
    }
  }

  UnoCard draw() {
    if (cards.isEmpty) shuffle();
    return cards.removeAt(Random().nextInt(cards.length));
  }

  List<UnoCard> drawMany(int amount) {
    return .generate(amount, (_) => draw());
  }

  void play(UnoCard card) {
    discard.add(topCard);
    topCard = card;
  }

  void decideColor(UnoColor? color) {
    topCard.decidedColor = color;
  }

  UnoColor? get color => topCard.decidedColor ?? topCard.color;
  UnoColor? get decidedColor => topCard.decidedColor;
}

final class UnoGame({
  required final bool stacking,
}) extends MultiplayerGame {
  @override
  MultiplayerGameInfo get info => .new(id: "uno", name: "Uno", description: "Classic Uno!", minPlayers: 2, maxPlayers: 30);

  CancelableOperation? waiting;

  @override
  Future<void> onGameStart(GameContext context) async {
    final deck = UnoDeck.generate();

    deck.onShuffle((newDeck) async {
      await tryMessageAllPlayers((_) => .new(
        embeds: [
          .new(
            color: systemColor,
            description: newDeck ? "A new deck was added to the cards." : "The discard pile was shuffled.",
          ),
        ],
      ));
    });

    bool direction = true; // true = forward
    int index = Random().nextInt(players.length);

    int toDraw = 0;
    int toSkip = 0;

    await tryMessageAllPlayers((_) => .new(
      embeds: [
        .new(
          color: alertColor,
          description: "# Uno!",
        ),
        .new(
          color: systemColor,
          description: "The starting card is a **${deck.topCard}**",
        ),
        .new(
          color: systemColor,
          description: "*${players[index].name}* will start the game.",
        ),
      ],
    ));

    if (shouldHalt) return;

    final hands = {
      for (final player in players) player: [
        ...deck.drawMany(7),
      ],
    };

    int nextIndex(int i) {
      if (direction) {
        i++;
        if (i >= players.length) i = 0;
      } else {
        i--;
        if (i < 0) i = players.length - 1;
      }

      return i;
    }

    void moveIndex([int amount = 1]) {
      for (int i = 0; i < amount; i++) {
        index = nextIndex(index);
      }
    }

    while (true) {
      final player = players.elementAtOrNull(index);

      if (player == null) {
        index = 0;
        continue;
      }

      final hand = hands[player]!..sort((a, b) {
        if (a.color != b.color) return (a.color?.index ?? -1).compareTo(b.color?.index ?? -1);
        if (a.type != b.type) return a.type.index.compareTo(b.type.index);
        return (a.number ?? 10).compareTo(b.number ?? 10);
      });

      UnoCard? toPlay;
      bool draw = false;

      if (toSkip > 0) {
        if (player is GameRealPlayer) {
          await tryMessagePlayer(player, .new(
            embeds: [
              .new(
                color: alertColor,
                description: "**You were skipped!**",
              ),
            ],
          ));
        }

        await tryMessageAllPlayers(
          (_) => .new(
            embeds: [
              .new(
                color: alertColor,
                description: "*${player.name}* was skipped!",
              ),
            ],
          ),
          except: [player],
        );

        toSkip--;
      } else if (toDraw > 0) {
        final canPlay = hand.where((x) {
          if (deck.topCard.type == .wildDraw4) return x.type == .wildDraw4;
          return x.isDraw;
        }).toSet();

        Future<void> draw() async {
          final cards = deck.drawMany(toDraw);
          hand.addAll(cards);

          if (player is GameRealPlayer) {
            await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: alertColor,
                  description: "**You have to draw $toDraw cards.**\nYou now have **${hand.length}** cards.\n\nThe cards you drew: ${cards.join(", ")}",
                ),
              ],
            ));
          }

          await tryMessageAllPlayers(
            (_) => .new(
              embeds: [
                .new(
                  color: alertColor,
                  description: "*${player.name}* has to draw **$toDraw** cards!",
                ),
              ],
            ),
            except: [player],
          );

          toDraw = 0;
        }

        if (!stacking || canPlay.isEmpty) {
          await draw();
        } else {
          if (player is GameRealPlayer) {
            final tag = "unodraw$toDraw${Random().nextInt(1000000)}";

            final m = await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: deck.color?.discordColor ?? wildColor,
                  description: "**Current card**: **${deck.topCard}**\n**Cards you will have to draw**: **$toDraw**\n\n**Your hand**: ${hand.join(", ")}\n\nStacking is enabled! This means that because you have draw cards you could play on this ${deck.topCard}, you can add 2 or 4 cards to however many the next person will have to draw!",
                ),
              ],
              components: [
                for (final cards in canPlay.slices(5)) ActionRowBuilder(
                  components: cards.mapToList((card) {
                    final count = hand.where((x) => x == card).length;

                    return ButtonBuilder(customId: tag + card.serialize(), label: [
                      card,
                      if (count > 2) "(x$count)",
                    ].join(" "), style: switch (card.type) {
                      .wildDraw4 => .danger,
                      .draw2 => .primary,
                      _ => .primary,
                    });
                  }),
                ),
                ActionRowBuilder(components: [
                  ButtonBuilder.secondary(customId: "${tag}draw", label: "Draw $toDraw"),
                ]),
              ],
            ));

            if (m == null) continue;
            if (shouldHalt) return;

            final subscription = onPlayerLeaveUnexpectedStream.stream.listen((x) {
              if (x.$1 != player) return;
              Logger.print("Uno", "Cleaning up on operation ${waiting.runtimeType} for player ${x.$1.name} (${x.$1.id})...");
              waiting?.cancel();
            });

            final completer = Completer<void>();

            final click = context.client.onMessageComponentInteraction.where((e) {
              final i = e.interaction;

              return i.channelId == player.channel.id && (i.user?.id ?? i.member?.id) == player.user.id && i.data.customId.startsWith(tag);
            }).listen(null);

            click.onData((x) async {
              if (completer.isCompleted) return;
              final id = x.interaction.data.customId.replaceFirst(tag, "");

              if (id == "draw") {
                await draw();
              } else {
                toPlay = UnoCard.deserialize(id);
              }

              completer.complete();

              await tryCatchA(() async {
                await x.interaction.respond(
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
          } else {
            toPlay = canPlay.firstWhereOrNull((x) => x.type == .draw2) ?? canPlay.random();
          }
        }
      } else {
        final canPlay = hand.where((x) => x.canBePlayedOn(deck.topCard)).toSet();

        if (canPlay.isEmpty) {
          draw = true;

          if (player is GameRealPlayer) {
            await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: deck.color?.discordColor ?? wildColor,
                  description: "**Current card**: **${deck.topCard}**\n**Your hand**: ${hand.join(", ")}\n\nYou can't play anything! You'll have to draw.",
                ),
              ],
            ));
          }

          if (shouldHalt) return;
        } else {
          if (player is GameRealPlayer) {
            final tag = "unohand${Random().nextInt(1000000)}";

            final m = await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: deck.color?.discordColor ?? wildColor,
                  description: "**Current card**: **${deck.topCard}**\n**Your hand**: ${hand.join(", ")}",
                ),
              ],
              components: [
                for (final cards in canPlay.slices(5)) ActionRowBuilder(
                  components: cards.mapToList((card) {
                    final count = hand.where((x) => x == card).length;

                    return ButtonBuilder(customId: tag + card.serialize(), label: [
                      card,
                      if (count > 2) "(x$count)",
                    ].join(" "), style: switch (card.type) {
                      .wild || .wildDraw4 => .danger,
                      .skip || .reverse || .draw2 => .success,
                      _ => .primary,
                    });
                  }),
                ),
                ActionRowBuilder(components: [
                  ButtonBuilder.secondary(customId: "${tag}draw", label: "Draw"),
                ]),
              ],
            ));

            if (m == null) continue;
            if (shouldHalt) return;

            final subscription = onPlayerLeaveUnexpectedStream.stream.listen((x) {
              if (x.$1 != player) return;
              Logger.print("Uno", "Cleaning up on operation ${waiting.runtimeType} for player ${x.$1.name} (${x.$1.id})...");
              waiting?.cancel();
            });

            final completer = Completer<void>();

            final click = context.client.onMessageComponentInteraction.where((e) {
              final i = e.interaction;

              return i.channelId == player.channel.id && (i.user?.id ?? i.member?.id) == player.user.id && i.data.customId.startsWith(tag);
            }).listen(null);

            click.onData((x) async {
              if (completer.isCompleted) return;
              final id = x.interaction.data.customId.replaceFirst(tag, "");

              if (id == "draw") {
                draw = true;
              } else {
                toPlay = UnoCard.deserialize(id);
              }

              completer.complete();

              await tryCatchA(() async {
                await x.interaction.respond(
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
          } else {
            final actionCards = canPlay.where((x) => x.isAction);
            final numberCards = canPlay.where((x) => x.isNumber);

            toPlay = actionCards.nullIfEmpty?.random() ?? numberCards.nullIfEmpty?.random() ?? canPlay.random();
          }
        }
      }

      if (draw) {
        if (shouldHalt) return;
        final card = deck.draw();

        await tryMessageAllPlayers(
          (_) => .new(
            embeds: [
              .new(
                color: alertColor,
                description: "*${player.name}* will draw a card.",
              ),
            ],
          ),
          except: [player],
        );

        if (player is GameRealPlayer) {
          await tryMessagePlayer(player, .new(
            embeds: [
              .new(
                color: alertColor,
                description: "You will draw a card...",
              ),
            ],
          ));

          await Future.delayed(.new(seconds: 2));
          if (shouldHalt) return;

          if (card.canBePlayedOn(deck.topCard)) {
            final tag = "unodraw${Random().nextInt(1000000)}";
            bool? play;

            final m = await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: alertColor,
                  description: "**You drew a $card!**\nDo you want to play it?",
                ),
              ],
              components: [
                ActionRowBuilder(components: [
                  ButtonBuilder.primary(customId: "${tag}play", label: "Play"),
                  ButtonBuilder.secondary(customId: "${tag}skip", label: "Skip"),
                ]),
              ],
            ));

            if (m == null) continue;
            if (shouldHalt) return;

            final subscription = onPlayerLeaveUnexpectedStream.stream.listen((x) {
              if (x.$1 != player) return;
              Logger.print("Uno", "Cleaning up on operation ${waiting.runtimeType} for player ${x.$1.name} (${x.$1.id})...");
              waiting?.cancel();
            });

            final completer = Completer<void>();

            final click = context.client.onMessageComponentInteraction.where((e) {
              final i = e.interaction;

              return i.channelId == player.channel.id && (i.user?.id ?? i.member?.id) == player.user.id && (i.data.customId == "${tag}play" || i.data.customId == "${tag}skip");
            }).listen(null);

            click.onData((e) async {
              if (completer.isCompleted) return;
              play = e.interaction.data.customId == "${tag}play";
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

            if (play == true) {
              toPlay = card;
            } else if (play == false) {
              hand.add(card);
            } else {
              onPlayerLeaveUnexpected(player, PlayerTimeoutException(player.user));
              break;
            }
          } else {
            hand.add(card);

            await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: alertColor,
                  description: "**You drew a $card.**",
                ),
              ],
            ));

            if (shouldHalt) return;
          }
        } else {
          if (card.canBePlayedOn(deck.topCard)) {
            toPlay = card;
          } else {
            hand.add(card);
          }
        }
      }

      if (toPlay != null) {
        for (int i = 0; i < hand.length; i++) {
          if (hand[i] == toPlay) {
            hand.removeAt(i);
            break;
          }
        }

        final card = toPlay!;
        deck.play(card);
        if (shouldHalt) return;

        if (player is GameRealPlayer) {
          await tryMessagePlayer(player, .new(
            embeds: [
              .new(
                color: deck.color?.discordColor ?? wildColor,
                description: "You played a **$card**!\nYou now have **${hand.length}** card${hand.length == 1 ? "" : "s"}.",
              ),
            ],
          ));
        }

        await tryMessageAllPlayers((_) => .new(
          embeds: [
            .new(
              color: deck.color?.discordColor ?? wildColor,
              description: "*${player.name}* played a **$card**!\nThey now have **${hand.length}** card${hand.length == 1 ? "" : "s"}.",
            ),
          ],
        ), except: [player]);

        if (shouldHalt) return;

        if (hand.length == 1) {
          await tryMessageAllPlayers((_) => .new(
            embeds: [
              .new(
                color: systemColor,
                description: "***${player.name}* calls uno!**",
              ),
            ],
          ));
        } else if (hand.isEmpty) {
          if (player is GameRealPlayer) {
            await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: systemColor,
                  description: "# You are out of cards and won the game!",
                ),
              ],
            ));
          }

          await tryMessageAllPlayers((_) => .new(
            embeds: [
              .new(
                color: systemColor,
                description: "# *${player.name}* is out of cards and wins the game!",
              ),
            ],
          ), except: [player]);

          break;
        }

        if (shouldHalt) return;

        if (card.type == .draw2 || card.type == .wildDraw4) {
          toDraw += card.type == .wildDraw4 ? 4 : 2;
        }

        if (card.type == .skip) {
          toSkip++;
        }

        if (card.type == .reverse) {
          if (players.length == 2) {
            toSkip++;
          } else {
            direction = !direction;
          }
        }

        if (card.isWild) {
          if (player is GameRealPlayer) {
            final tag = "unowildcolor${Random().nextInt(1000000)}";
            UnoColor? color;

            final m = await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: wildColor,
                  description: "Which color would you like to select for your wild?",
                ),
              ],
              components: [
                ActionRowBuilder(components: UnoDeck.colors.mapToList((color) {
                  return ButtonBuilder.primary(
                    customId: "$tag${color.index}",
                    label: "${color.pretty} (x${hand.where((x) => x.color == color).length})",
                    emoji: context.client.getTextEmoji(color.emoji),
                  );
                })),
              ],
            ));

            if (m == null) continue;
            if (shouldHalt) return;

            final subscription = onPlayerLeaveUnexpectedStream.stream.listen((x) {
              if (x.$1 != player) return;
              Logger.print("Uno", "Cleaning up on operation ${waiting.runtimeType} for player ${x.$1.name} (${x.$1.id})...");
              waiting?.cancel();
            });

            final completer = Completer<void>();

            final click = context.client.onMessageComponentInteraction.where((e) {
              final i = e.interaction;

              return i.channelId == player.channel.id && (i.user?.id ?? i.member?.id) == player.user.id && i.data.customId.startsWith(tag);
            }).listen(null);

            click.onData((e) async {
              if (completer.isCompleted) return;
              color = .values[.parse(e.interaction.data.customId.replaceFirst(tag, ""))];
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

            if (color != null) {
              deck.decideColor(color);
            } else {
              onPlayerLeaveUnexpected(player, PlayerTimeoutException(player.user));
              if (shouldHalt) return;
              break;
            }
          } else {
            final Map<UnoColor, int> counts = {
              for (final color in UnoDeck.colors) color: 0,
            };

            for (final card in hand) {
              if (card.color == null) continue;
              counts[card.color!] = counts[card.color!]! + 1;
            }

            final color = counts.entries.sorted((a, b) {
              return b.value.compareTo(a.value);
            }).first.key;

            deck.decideColor(color);
          }

          final color = deck.decidedColor!;

          if (player is GameRealPlayer) {
            await tryMessagePlayer(player, .new(
              embeds: [
                .new(
                  color: color.discordColor,
                  description: "You switched the color to **${color.pretty}**.",
                ),
              ],
            ));
          }

          await tryMessageAllPlayers((_) => .new(
            embeds: [
              .new(
                color: color.discordColor,
                description: "*${player.name}* switched the color to **${color.pretty}**.",
              ),
            ],
          ), except: [player]);
        }

        if (shouldHalt) return;
        moveIndex();
      } else {
        if (player is GameRealPlayer) {
          await tryMessagePlayer(player, .new(
            embeds: [
              .new(
                color: deck.color?.discordColor ?? wildColor,
                description: "You passed. You have **${hand.length}** card${hand.length == 1 ? "" : "s"}.",
              ),
            ],
          ));
        }

        await tryMessageAllPlayers((_) => .new(
          embeds: [
            .new(
              color: deck.color?.discordColor ?? wildColor,
              description: "*${player.name}* passed. They have **${hand.length}** card${hand.length == 1 ? "" : "s"}.",
            ),
          ],
        ), except: [player]);

        if (shouldHalt) return;
        moveIndex();
      }

      await Future.delayed(.new(seconds: 2));
      if (shouldHalt) return;
    }

    gameEnded();
  }

  @override
  Future<void> onPlayerLeaveUnexpected(GameRealPlayer player, UnexpectedPlayerLeaveException error) async {
    if (!players.contains(player)) return;
    await super.onPlayerLeaveUnexpected(player, error);

    await tryMessageAllPlayers(
      (x) => .new(
        embeds: [
          .new(
            color: systemColor,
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
            color: alertColor,
            description: error.personalMessage,
          ),
        ],
      ));
    } catch (_) {}
  }

  @override
  Future<void> onGameForceStop() async {
    return super.onGameForceStop();
  }
}
