import 'package:discord/discord.dart';

abstract class UnexpectedPlayerLeaveException implements Exception {
  final String message;

  new(this.message);

  String get personalMessage;

  @override
  String toString() {
    return "$runtimeType: $message";
  }
}

class PlayerForceLeaveException extends UnexpectedPlayerLeaveException {
  new(User user) : super("User ${user.id} (${user.username}) left the game.");

  @override
  String get personalMessage => "You left the game.";
}

class PlayerKickException extends UnexpectedPlayerLeaveException {
  new(User user) : super("User ${user.id} (${user.username}) was kicked from the game.");

  @override
  String get personalMessage => "You were kicked from the game.";
}

class PlayerDMFailException extends UnexpectedPlayerLeaveException {
  new(User user, Object error) : super("User ${user.id} (${user.username}) DM failed: $error");

  @override
  String get personalMessage => "You were disconnected because we couldn't DM you.";
}

class PlayerTimeoutException extends UnexpectedPlayerLeaveException {
  new(User user) : super("User ${user.id} (${user.username}) timed out");

  @override
  String get personalMessage => "You were disconnected because you timed out.";
}
