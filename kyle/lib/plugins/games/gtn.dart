import 'package:discord/discord.dart';

final class GuessTheNumberGame({
  required final int min,
  required final int max,
}) extends MultiplayerGame {
  @override
  MultiplayerGameSettings get settings => throw UnimplementedError();
}
