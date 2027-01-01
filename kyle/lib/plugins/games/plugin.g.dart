// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'plugin.dart';

// **************************************************************************
// ParentSlashCommandGenerator
// **************************************************************************

extension on GamesCommand {
  List<OptionData> commandOptions(BuildContext context) => [
    () {
      return OptionData(
        name: "guess-the-number",
        function: this.guesstheNumber,
        builder: .subCommand(
          name: "guess-the-number",
          description: "Guess the number!",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(4),
                name: "minimum",
                description: "Minimum number to guess, inclusive.",
                isRequired: true,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(4),
                name: "maximum",
                description: "Maximum number to guess, inclusive.",
                isRequired: true,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(5),
                name: "private",
                description:
                    "Whether this game should not be shown in autocomplete.",
                isRequired: false,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<int>(
              name: "minimum",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(4),
                  name: "minimum",
                  description: "Minimum number to guess, inclusive.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<int>(
              name: "maximum",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(4),
                  name: "maximum",
                  description: "Maximum number to guess, inclusive.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<bool>(
              name: "private",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(5),
                  name: "private",
                  description:
                      "Whether this game should not be shown in autocomplete.",
                  isRequired: false,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
        ],
        requiredPerms: .parse(0),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "blackjack",
        function: this.blackjack,
        builder: .subCommand(
          name: "blackjack",
          description: "Blackjack!",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(4),
                name: "rounds",
                description: "How many rounds to play!",
                isRequired: true,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: 1,
                maxValue: 20,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(5),
                name: "private",
                description:
                    "Whether this game should not be shown in autocomplete.",
                isRequired: false,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<int>(
              name: "rounds",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(4),
                  name: "rounds",
                  description: "How many rounds to play!",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: 1,
                  maxValue: 20,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<bool>(
              name: "private",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(5),
                  name: "private",
                  description:
                      "Whether this game should not be shown in autocomplete.",
                  isRequired: false,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
        ],
        requiredPerms: .parse(0),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "uno",
        function: this.uno,
        builder: .subCommand(
          name: "uno",
          description: "Uno!",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(5),
                name: "stacking",
                description: "Allow stacking draw 2's on draw 2's and draw 4's on draw 4's and draw 2's. Defaults to true.",
                isRequired: false,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(5),
                name: "private",
                description:
                    "Whether this game should not be shown in autocomplete.",
                isRequired: false,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<bool>(
              name: "stacking",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(5),
                  name: "stacking",
                  description: "Allow stacking draw 2's on draw 2's and draw 4's on draw 4's and draw 2's. Defaults to true.",
                  isRequired: false,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<bool>(
              name: "private",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(5),
                  name: "private",
                  description:
                      "Whether this game should not be shown in autocomplete.",
                  isRequired: false,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
        ],
        requiredPerms: .parse(0),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    ...subcommandGroups(context.bot).map((x) => x.build(context)),
  ];
}
