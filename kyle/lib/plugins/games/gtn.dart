import 'dart:async';
import 'dart:math';

import 'package:discord/discord.dart';

final class GuessTheNumberGame({
  required final int min,
  required final int max,
}) extends MultiplayerGame {
  @override
  MultiplayerGameInfo get info => .new(id: "gtn", name: "Guess the Number", description: "Guess the number! Each player takes turns to guess the number, and the game will tell you if the number is higher or lower than the guess.", minPlayers: 1, allowBots: true);

  @override
  Future<void> onGameStart(GameContext context) async {
    final List<Guess> guesses = [];
    final actual = Random.secure().nextInt(max + 1 - min) + min;
    int i = Random().nextInt(players.length);

    ({int high, int low}) getRange() {
      int high = max;
      int low = min;

      for (final guess in guesses) {
        if (guess.higher) {
          final rep = guess.number + 1;
          if (low > rep) continue;
          low = rep;
        } else {
          final rep = guess.number - 1;
          if (high < rep) continue;
          high = rep;
        }
      }

      return (high: high, low: low);
    }

    String printRange() {
      final x = getRange();
      return "${x.low}-${x.high}";
    }

    while (true) {
      if (shouldHalt) return;
      final player = players.elementAtOrNull(i);

      if (player == null) {
        i = 0;
        continue;
      }

      await tryMessageAllPlayers(
        (x) => .new(
          embeds: [
            .new(
              color: Colors.blue,
              description: "# It's *${player.name}*'s turn!\n\nGuesses: **${guesses.length}**\nRange: **${printRange()}** (inclusive)",
            ),
          ],
          allowedMentions: .new(),
        ),
        except: [player],
      );

      if (player is GameRealPlayer) {
        final m = await tryMessagePlayer(
          player,
          .new(
            embeds: [
              .new(
                color: Colors.purple,
                description: "# It's your turn!\nSend your guess below! It must be a valid number that's between **$min** and **$max** (inclusive).\nYou have **2 minutes** to guess before you time out.\n\nGuesses: **${guesses.length}**\nRange: **${printRange()}** (inclusive)",
              ),
            ],
            allowedMentions: .new(),
          ),
        );

        if (m == null) continue;
        if (shouldHalt) return;

        int? guess;

        try {
          await () async {
            await for (final event in context.client.onMessageCreate) {
              if (event.message.channelId != player.channel.id) continue;
              if (event.message.author.id != player.user.id) continue;

              String? error;
              guess = .tryParse(event.message.content);

              if (guess == null) {
                error = "Invalid number.";
              } else {
                if (guess! < min) error = "Number too low.";
                else if (guess! > max) error = "Number too hig.";
                else break;
              }

              guess = null;

              final m = await tryMessagePlayer(
                player,
                .new(
                  embeds: [
                    .new(
                      color: Colors.red,
                      description: error,
                    ),
                  ],
                  allowedMentions: .new(),
                ),
              );

              if (m == null) break;
            }
          }().timeout(.new(minutes: 1));
        } on TimeoutException catch (_) {}

        if (shouldHalt) return;

        if (guess == null) {
          await onPlayerLeaveUnexpected(player, PlayerTimeoutException(player.user));
          continue;
        }

        guesses.add(.new(playerName: player.name, higher: actual > guess!, number: guess!));
      } else {
        await Future.delayed(.new(seconds: Random().nextInt(2) + 2));

        final range = getRange();
        final guess = range.low + ((range.high - range.low) / 2).ceil();

        guesses.add(.new(playerName: player.name, higher: actual > guess, number: guess));
      }

      if (shouldHalt) return;
      final guess = guesses.last;

      if (guess.number == actual) {
        await tryMessageAllPlayers(
          (x) => .new(
            embeds: [
              .new(
                color: Colors.green,
                description: "# *${player.name}* got it!\n\nGuesses: **${guesses.length}**\nNumber: **$actual**",
              ),
            ],
            allowedMentions: .new(),
          ),
        );

        gameEnded();
        return;
      }

      await tryMessageAllPlayers(
        (x) => .new(
          embeds: [
            .new(
              color: Colors.orange,
              description: "*${player.name}* guessed **${guess.number}**, but the actual number is **${guess.higher ? "higher" : "lower"}**...",
            ),
          ],
          allowedMentions: .new(),
        ),
      );

      await Future.delayed(.new(seconds: 1));
      i++;

      if (i >= players.length) i = 0;
      if (shouldHalt) return;
    }
  }

  @override
  Future<void> onGameForceStop() {
    return super.onGameForceStop();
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
}

final class Guess({
  required final String playerName,
  required final bool higher,
  required final int number,
});
