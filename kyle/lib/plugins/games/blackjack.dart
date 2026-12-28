import 'package:discord/discord.dart';

final class BlackjackGame({
  required final int rounds,
}) extends MultiplayerGame {
  @override
  MultiplayerGameInfo get info => throw UnimplementedError();

  @override
  void onGameStart(GameContext context) {
    // TODO: implement onGameStart
  }

  @override
  Future<void> onPlayerLeaveUnexpected(GameRealPlayer player, UnexpectedPlayerLeaveException error) {
    // TODO: implement onPlayerLeaveUnexpected
    throw UnimplementedError();
  }

  @override
  Future<void> onGameForceStop() {
    // TODO: implement onGameForceStop
    throw UnimplementedError();
  }
}
