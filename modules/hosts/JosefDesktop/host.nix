{
  flake.modules.nixos.JosefDesktop = {pkgs, ...}: {
    # Bootloader (UEFI — systemd-boot)
    boot = {
      loader = {
        systemd-boot.enable = true;
        efi = {
          canTouchEfiVariables = true;
        };
      };
      kernelPackages = pkgs.linuxPackages_latest;
    };

    networking = {
      networkmanager.enable = true;
      firewall.allowedUDPPorts = [9]; # WoL UDP port
      interfaces.eno1.wakeOnLan.enable = true;
    };
    powerManagement.enable = true;

    security.rtkit.enable = true;

    # TEMPORARY: the installer created `jhofer`, the flake's user is `josefhofer`
    # (shared with the Mac). Keeping `jhofer` declared stops the first switch from
    # deleting it, so there's still a sudo-capable login while migrating.
    # Remove once `josefhofer` has a password and the files are moved over.
    users.users.jhofer = {
      isNormalUser = true;
      extraGroups = ["networkmanager" "wheel"];
    };

    #FIX: is this correct to disable sleeping etc??
    # labels: os:nix
    systemd.targets = {
      sleep.enable = false;
      suspend.enable = false;
      hibernate.enable = false;
      hybrid-sleep.enable = false;
    };

    services = {
      logind.settings = {
        Login = {
          IdleAction = "ignore";
          IdleActionSec = 0;
        };
      };
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
      };
      printing.enable = true;
    };

    system.stateVersion = "26.11"; # fresh bare-metal install
  };
}
