{
  flake.modules.nixos.JosefDesktop = {
    config,
    lib,
    pkgs,
    vars,
    ...
  }: let
    onNvidia = lib.elem "nvidia" config.services.xserver.videoDrivers;
  in {
    programs = {
      hyprland = {
        enable = true;
        xwayland.enable = true;
      };
      nautilus-open-any-terminal = {
        enable = true;
        terminal = "kitty";
      };
    };

    catppuccin = {
      enable = true;
      autoEnable = false;
      flavor = "macchiato";
      sddm.enable = true;
    };

    services = {
      desktopManager.plasma6.enable = false;
      displayManager = {
        sddm = {
          enable = true;
          wayland.enable = true;
          package = pkgs.kdePackages.sddm;
        };
        # Disk is LUKS-encrypted; caelestia locks on idle and before suspend.
        autoLogin = {
          enable = true;
          user = vars.user.name;
        };
        defaultSession = "hyprland";
      };

      # Held Caps Lock = ctrl+alt+super, the same hyper key agate gives on macOS.
      keyd = {
        enable = true;
        keyboards.default = {
          ids = ["*"];
          settings = {
            main = {
              capslock = "layer(hyper)";
              "102nd" = "grave"; # Map the physical ISO key to ^
              grave = "102nd"; # Map the physical top-left key to <
            };
            "hyper:C-A-M" = {};
          };
        };
      };
    };

    environment = {
      etc = lib.mkIf onNvidia {
        "nvidia/nvidia-application-profiles-rc.d/50-limit-free-buffer-pool-in-wayland-compositors.json" = {
          text = ''
            {
                "rules": [
                    {
                        "pattern": {
                            "feature": "procname",
                            "matches": "Hyprland"
                        },
                        "profile": "Limit Free Buffer Pool On Wayland Compositors"
                    },
                    {
                        "pattern": {
                            "feature": "procname",
                            "matches": "sunshine"
                        },
                        "profile": "Limit Free Buffer Pool On Wayland Compositors"
                    }
                ],
                "profiles": [{
                    "name": "Limit Free Buffer Pool On Wayland Compositors",
                    "settings": [{
                        "key": "GLVidHeapReuseRatio",
                        "value": 0
                    }]
                }]
            }
          '';
        };
      };
      sessionVariables =
        {
          NIXOS_OZONE_WL = "1";
          XDG_SESSION_TYPE = "wayland";
        }
        // lib.optionalAttrs onNvidia {
          GBM_BACKEND = "nvidia-drm";
          LIBVA_DRIVER_NAME = "nvidia";
          NVD_BACKEND = "direct";
          WLR_NO_HARDWARE_CURSORS = "1";
          __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        };
      systemPackages = with pkgs; [
        # FIX: nautilus is kinda broken
        # labels: os:nix
        nautilus
        swaylock # Screen lock
        wl-clipboard # Clipboard utilities
        grim # Screenshot
        slurp # Region selection
        hyprpaper # Wallpaper
        brightnessctl # Brightness control
        playerctl # Media control
        cliphist # Clipboard manager
      ];
    };

    xdg.portal = {
      enable = true;
      config.common.default = "*";
    };
  };
}
