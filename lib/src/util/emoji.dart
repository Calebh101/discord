import 'dart:convert';

import 'package:discord/discord.dart';
import 'package:http/http.dart' as http;
import 'package:nyxx/src/utils/parsing_helpers.dart';

final Uri emojiDefinitionsUrl = .parse("https://raw.githubusercontent.com/Paillat-dev/discord-emojis/refs/heads/master/build/emojis.json");

List<EmojiDefinition>? cachedEmojiDefinitions;
DateTime? emojiDefinitionsCachedAt;

/// List all the emoji definitions currently available.
///
/// This method caches results for 4 hours.
Future<List<EmojiDefinition>> getEmojiDefinitions() async {
  // TODO: Fix. The above URL died.
  return [];

  if (cachedEmojiDefinitions != null && emojiDefinitionsCachedAt!.add(.new(hours: 4)).isAfter(.timestamp())) {
    return cachedEmojiDefinitions!;
  } else {
    final response = await http.get(emojiDefinitionsUrl);
    final data = jsonDecode(utf8.decode(response.bodyBytes))['emojiDefinitions'];

    emojiDefinitionsCachedAt = .timestamp();

    return cachedEmojiDefinitions = [
      for (final raw in data)
        EmojiDefinition(
          primaryName: raw['primaryName'] as String,
          names: parseMany(raw['names'] as List),
          surrogates: raw['surrogates'] as String,
          utf32Codepoints: parseMany(raw['utf32codepoints'] as List),
          assetFilename: raw['assetFileName'] as String,
          assetUrl: Uri.parse(raw['assetUrl']),
          category: raw['category'] as String,
          alternateSurrogates: raw['alternativeSurrogates'] as String?,
          alternateUtf32Codepoints: maybeParseMany(raw['alternativeUtf32codepoints']),
        ),
    ];
  }
}
