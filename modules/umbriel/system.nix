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
    programs.umbriel = {
      enable = true;
      # TODO: drop once Umbriel can set window corner radii per corner
      package = pkgs.umbriel.overrideAttrs (old: {
        patches = (old.patches or []) ++ [./umbriel-square-bottom-corners.patch];
      });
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
        # Disk is LUKS-encrypted; Noctalia locks on idle and before suspend.
        autoLogin = {
          enable = true;
          user = vars.user.name;
        };
        defaultSession = "umbriel";
      };

      # Secret Service for Discord Phoenix and libsecret apps. Keyring has a blank password: autologin gives PAM nothing to unlock it with.
      gnome.gnome-keyring.enable = true;

      upower.enable = true; # Noctalia's battery widget (the MX Master via hidpp)
      power-profiles-daemon.enable = true;

      # Held Caps Lock = ctrl+alt+super, the same hyper key agate gives on macOS.
      keyd = {
        enable = true;
        keyboards.default = {
          # xremap's output device: keyd feeds xremap, so grabbing it back loops every key.
          ids = ["*" "-1234:5678"];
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
                            "matches": "umbriel"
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
          __GLX_VENDOR_LIBRARY_NAME = "nvidia";
        };
      systemPackages = with pkgs; [
        wl-clipboard # Clipboard utilities
        grim # Screenshot
        slurp # Region selection
        brightnessctl # Brightness control
        playerctl # Media control
      ];
    };

    xdg.portal = {
      enable = true;
      config.common.default = "*";
    };
  };
}
