// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'presence.dart';

// **************************************************************************
// ParentSlashCommandGenerator
// **************************************************************************

extension on PresenceCommand {
  List<OptionData> commandOptions(BuildContext context) => [
    () {
      return OptionData(
        name: "refresh",
        function: this.refresh,
        builder: .subCommand(
          name: "refresh",
          description: "Refresh the bot's presence.",
          options: [],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: null,
        requiredPerms: .parse(1),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "clear-override",
        function: this.clearOverride,
        builder: .subCommand(
          name: "clear-override",
          description: "Clear the override of the bot's presence.",
          options: [],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: null,
        requiredPerms: .parse(1),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "set-override",
        function: this.setOverride,
        builder: .subCommand(
          name: "set-override",
          description: "Set an override for the bot's presence.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "text",
                description: "The text of the status.",
                isRequired: true,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: 1,
                maxLength: 128,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .string,
                name: "type",
                description: "The type of the activity.",
                isRequired: true,
                choices: PresenceType.values.map((v) {
                  return CommandOptionChoiceBuilder(
                    name: v.pretty,
                    value: v.name,
                    nameLocalizations: null,
                  );
                }).toList(),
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
            return OptionData<String>(
              name: "text",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "text",
                  description: "The text of the status.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: 1,
                  maxLength: 128,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: null,
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<PresenceType>(
              name: "type",
              builder: () {
                return CommandOptionBuilder(
                  type: .string,
                  name: "type",
                  description: "The type of the activity.",
                  isRequired: true,
                  choices: PresenceType.values.map((v) {
                    return CommandOptionChoiceBuilder(
                      name: v.pretty,
                      value: v.name,
                      nameLocalizations: null,
                    );
                  }).toList(),
                  hasAutocomplete: false,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              converter: (_, value) {
                return PresenceType.values.firstWhere((x) => x.name == value);
              },
              plugin: context.plugin,
            );
          }(),
        ],
        requiredPerms: .parse(1),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    ...subcommandGroups(context.bot).map((x) => x.build(context)),
  ];
}
