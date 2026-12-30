// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'games.dart';

// **************************************************************************
// ParentSlashCommandGenerator
// **************************************************************************

extension on MultiplayerGameCommands {
  List<OptionData> commandOptions(BuildContext context) => [
    () {
      return OptionData(
        name: "start",
        function: this.start,
        builder: .subCommand(
          name: "start",
          description: "Start a game.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to start.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to start.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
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
        name: "stop",
        function: this.stop,
        builder: .subCommand(
          name: "stop",
          description: "Stop a game before it's started.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to stop.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to stop.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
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
        name: "force-stop",
        function: this.forceStop,
        builder: .subCommand(
          name: "force-stop",
          description: "Force-stop a game.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to force-stop.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to force-stop.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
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
        name: "join",
        function: this.join,
        builder: .subCommand(
          name: "join",
          description: "Join a game before it's started.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to join.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to join.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => PublicMultiplayerGamesAutocomplete(),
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
        name: "leave",
        function: this.leave,
        builder: .subCommand(
          name: "leave",
          description: "Leave a game.",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to leave.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to leave.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => CurrentMultiplayerGameAutocomplete(),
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
        name: "add-bot",
        function: this.addBot,
        builder: .subCommand(
          name: "add-bot",
          description: "Add a bot to a game!",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to add a bot to.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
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
                name: "amount",
                description: "The amount of bots to add.",
                isRequired: false,
                choices: null,
                hasAutocomplete: false,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: 1,
                maxValue: 20,
              );
            }(),
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to add a bot to.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<int>(
              name: "amount",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(4),
                  name: "amount",
                  description: "The amount of bots to add.",
                  isRequired: false,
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
        ],
        requiredPerms: .parse(0),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "remove-bot",
        function: this.removeBot,
        builder: .subCommand(
          name: "remove-bot",
          description: "Remove a bot from a game...",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to remove a bot from.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "name",
                description: "The name of the bot.",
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
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to remove a bot from.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<String>(
              name: "name",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "name",
                  description: "The name of the bot.",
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
        ],
        requiredPerms: .parse(0),
        needsGuild: false,
        otherPerms: null,
        plugin: context.plugin,
      );
    }(),
    () {
      return OptionData(
        name: "kick",
        function: this.kick,
        builder: .subCommand(
          name: "kick",
          description: "Force-remove a player from a game...",
          options: [
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "game",
                description: "The game to remove a bot from.",
                isRequired: true,
                choices: null,
                hasAutocomplete: true,
                channelTypes: null,
                minLength: null,
                maxLength: null,
                minValue: null,
                maxValue: null,
              );
            }(),
            () {
              return CommandOptionBuilder(
                type: .new(3),
                name: "id",
                description: "User ID of the player.",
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
          ],
          nameLocalizations: null,
          descriptionLocalizations: null,
        ),
        autocomplete: null,
        options: [
          () {
            return OptionData<MultiplayerGameManager<MultiplayerGame>>(
              name: "game",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "game",
                  description: "The game to remove a bot from.",
                  isRequired: true,
                  choices: null,
                  hasAutocomplete: true,
                  channelTypes: null,
                  minLength: null,
                  maxLength: null,
                  minValue: null,
                  maxValue: null,
                );
              }(),
              autocomplete: () => MyMultiplayerGamesAutocomplete(),
              plugin: context.plugin,
            );
          }(),
          () {
            return OptionData<String>(
              name: "id",
              builder: () {
                return CommandOptionBuilder(
                  type: .new(3),
                  name: "id",
                  description: "User ID of the player.",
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
