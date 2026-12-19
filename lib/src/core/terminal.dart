

import 'dart:async';
import 'dart:io';

import 'package:discord/discord.dart' hide Option;

final class ExitCode {
  const ExitCode._();

  static const int success = 0;
  static const int restart = 101;
  static const int error = 1;
}

final class TerminalCommand {
  final Char key;
  final String description;
  final void Function() callback;

  const TerminalCommand(this.key, this.description, this.callback);
}

final class TerminalHandler {
  final DiscordBot bot;

  new(this.bot);

  static bool isStdinLocked = false;
  final List<TerminalCommand> commands = [];
  late Future<void> Function([int code]) close;

  void addCommand(TerminalCommand command) {
    commands.add(command);
  }

  static String? askForInput(String message) {
    try {
      TerminalHandler.claim();
      stdout.write('$message >> ');
      final input = stdin.readLineSync();
      return input?.nullIfEmptyTrimmed;
    } finally {
      TerminalHandler.unclaim();
    }
  }

  void restoreTerminal() {
    tryCatch(() => stdin.lineMode = true);
    tryCatch(() => stdin.echoMode = true);
  }

  Future<void> init() async {
    commands.addAll([
      TerminalCommand(Char.from("h"), "Get all terminal commands.", () async {
        for (final command in commands) {
          Logger.print("Command", "${command.key.string}  ${command.description}");
        }
      }),
      TerminalCommand(Char.from("q"), "Stop the bot.", () async {
        await close();
      }),
      TerminalCommand(Char.from("r"), "Send the exit code to restart the bot.", () async {
        await close.call(ExitCode.restart);
      }),
      TerminalCommand(Char.from("p"), "Get latency stats.", () async {
        bot.clients.runIndexed((i, k, client) {
          final latency = client.httpHandler.latency;
          final realLatency = client.httpHandler.realLatency;
          final gatewayLatency = client.gateway.latency;

          Logger.print("Ping", "${i + 1}. HTTP latency: ${formatLatency(latency)}\n${i + 1}. Real latency: ${formatLatency(realLatency)}\n${i + 1}. Gateway latency: ${formatLatency(gatewayLatency)}");
        });
      }),
    ]);

    final List<StreamSubscription> subscriptions = [];
    bool closing = false;

    close = ([int code = ExitCode.success]) async {
      if (closing) return;
      closing = true;

      try {
        for (final plugin in bot.plugins) {
          await plugin.onClose(bot, code);
        }
      } catch (e) {
        Logger.warn("Close", "Unable to close plugins: $e");
      }

      try {
        Logger.print("Close", "Closing clients...");
        await Future.wait(bot.clients.run((client) => client.close()));
      } catch (e) {
        Logger.warn("Close", "Unable to close clients: $e");
      }

      for (final x in subscriptions) {
        await x.cancel();
      }

      restoreTerminal();
      exit(code);
    };

    stdin.echoMode = false;
    stdin.lineMode = false;

    void onSignal(ProcessSignal signal) {
      Logger.print("Close", "Received ${signal.name}, closing...");
      close();
    }

    subscriptions.addAll([
      ProcessSignal.sigint.watch().listen(onSignal),
      if (!Platform.isWindows) ProcessSignal.sigterm.watch().listen(onSignal),
      if (!Platform.isWindows) ProcessSignal.sighup.watch().listen(onSignal),
      stdin.listen((List<int> data) {
        if (isStdinLocked || data.isEmpty) return;
        for (final x in commands) {
          if (x.key.code == data[0]) {
            x.callback();
          }
        }
      }),
    ]);
  }

  static void claim() {
    Logger.paused = true;
    isStdinLocked = true;
    stdin.lineMode = true;
    stdin.echoMode = true;
  }

  static void unclaim() {
    Logger.paused = false;
    stdin.lineMode = false;
    stdin.echoMode = false;
    isStdinLocked = false;
  }

  static String formatLatency(Duration latency) {
    return "${(latency.inMicroseconds / Duration.microsecondsPerMillisecond).toStringAsFixed(3)}ms";
  }
}
