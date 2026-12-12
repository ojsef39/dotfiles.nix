{
  flake.modules.nixos.JosefDesktop = {
    pkgs,
    vars,
    ...
  }: {
    hardware = {
      bluetooth.enable = true;
      # DDC/CI over i2c, so Noctalia's brightness slider (ddcutil) can dim the monitors.
      i2c.enable = true;
    };
    users.users.${vars.user.name}.extraGroups = ["i2c"];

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
    # No swap to hibernate to; suspend is driven by Noctalia's idle timeouts.
    systemd.targets = {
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
      # Keyboard and mouse share the Bolt receiver; any mouse nudge woke the PC right after suspending.
      udev.extraRules = ''
        ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c548", ATTR{power/wakeup}="disabled"
      '';
    };

    system.stateVersion = "26.11"; # fresh bare-metal install
  };
}
