class UnexpectedPlayerLeaveException implements Exception {
  final String message;

  new(this.message);

  @override
  String toString() {
    return "$runtimeType: $message";
  }
}
