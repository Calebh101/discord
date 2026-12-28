import 'package:discord/discord.dart';

List<Card> generateCards({
  int decks = 1,
  int suits = 4,
  Map<int, String> cards = const {
    1: "A",
    2: "2",
    3: "3",
    4: "4",
    5: "5",
    6: "6",
    7: "7",
    8: "8",
    9: "9",
    10: "10",
    11: "J",
    12: "Q",
    13: "K",
  },
}) {
  final List<Card> result = [];

  for (int deck = 0; deck < decks; deck++) {
    for (int suit = 0; suit < suits; suit++) {
      for (final (_, number, symbol) in cards.entriesAsRecords) {
        result.add(.new(number: number, symbol: symbol, suit: suit));
      }
    }
  }

  return result;
}

class Card({
  required final int number,
  required final String symbol,
  required final int suit,
}) {
  @override
  bool operator ==(Object other) {
    return other is Card && other.number == number && other.suit == suit;
  }
}
