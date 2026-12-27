import 'package:discord/discord.dart';

final class BlackjackGame({
  required final int rounds,
}) extends MultiplayerGame {
  @override
  MultiplayerGameSettings get settings => throw UnimplementedError();
}
