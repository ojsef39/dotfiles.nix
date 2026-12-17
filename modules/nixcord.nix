# SPDX-FileCopyrightText: 2024 Daniel Inama (frostplexx/dotfiles.nix), modified by Josef Hofer
# SPDX-License-Identifier: Apache-2.0
{
  # Opt-in: not in base or personal, so a downstream flake can import
  # `homeManager.nixcord` explicitly or leave Discord out.
  flake.modules.homeManager.nixcord = {
    config,
    inputs,
    lib,
    pkgs,
    ...
  }: let
    sunbird = config.programs.nixcord.discord.phoenix.sunbird;
    # Catppuccin Macchiato values from midnight's Electron flavor, set as the Phoenix theme's @param defaults
    catppuccinMacchiato = {
      bg_4 = "#24273a";
      bg_3 = "#1e2030";
      bg_2 = "#363a4f";
      bg_1 = "#494d64";
      text_1 = "#eaedfb";
      text_2 = "#cad3f5";
      text_3 = "#b8c0e0";
      text_4 = "#8087a2";
      text_5 = "#5b6078";
      border = "#757b99";
      accent_1 = "#d6b9f8";
      accent_2 = "#c8a2f6";
      accent_3 = "#c8a2f6";
      accent_4 = "#ba8af4";
      accent_5 = "#ac73f2";
    };
    midnightTheme = pkgs.runCommand "midnight-catppuccin-macchiato.theme.css" {} ''
      sed -E ${lib.concatStringsSep " " (lib.mapAttrsToList (param: color: "-e 's/^( \\* @param ${param} color )#[0-9a-f]{6}/\\1${color}/'") catppuccinMacchiato)} \
        ${inputs.midnight-discord}/phoenix/midnight.theme.css > $out
      ${lib.concatStringsSep "\n" (lib.mapAttrsToList (param: color: "grep -q '@param ${param} color ${color} ' $out") catppuccinMacchiato)}
    '';
  in {
    imports = [inputs.nixcord.homeModules.nixcord];

    programs.nixcord = {
      enable = true;
      discord.phoenix = {
        enable = true;
        clientMod = "sunbird";
        sunbird.themes.midnight = midnightTheme;
      };
      # NOTE: Vencord plugins from the Vesktop setup with no Sunbird equivalent:
      # alwaysAnimate, betterFolders, betterGifPicker, betterRoleContext,
      # betterSettings, betterUploadButton, crashHandler, experiments,
      # fakeProfileThemes, favoriteEmojiFirst, fixImagesQuality,
      # fullSearchContext, imageZoom, mentionAvatars, messageLinkEmbeds,
      # noDevtoolsWarning, noOnboardingDelay, plainFolderIcon,
      # previewMessage, quickMention, shikiCodeblocks, typingIndicator,
      # typingTweaks, validReply, webScreenShareFixes, whoReacted
      config.plugins.sunbird = {
        desktop-themes = {
          enable = true;
          theme = "file:midnight.theme.css";
        };
        anonymise-file-names.enable = true;
        bigger-stream-preview.enable = true;
        call-timer.enable = true;
        clear-urls.enable = true;
        double-click-voice-channel.enable = true;
        game-activity-toggle.enable = true;
        member-count.enable = true;
        message-latency.enable = true;
        no-f1.enable = true;
        no-telemetry.enable = true;
        permissions-viewer.enable = true;
        platform-indicators = {
          enable = true;
          messageHeaders = false;
        };
        read-all.enable = true;
        reverse-image-search.enable = true;
        send-timestamps.enable = true;
        taptap.enable = true;
        translate.enable = true;
        view-raw.enable = true;
      };
    };

    home.file."${sunbird.configDir}/themes/fonts" = {
      source = "${inputs.midnight-discord}/phoenix/fonts";
      recursive = true;
    };
  };
}
