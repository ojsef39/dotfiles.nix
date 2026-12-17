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

    # Bootloader (UEFI, systemd-boot signed by lanzaboote in secureboot.nix)
    boot = {
      loader = {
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

    systemd = {
      # The USB adapter is reset across suspend, which BlueZ does not treat as link loss, so it never reconnects.
      services.bluetooth-reconnect = let
        state = "/run/bluetooth-reconnect";
        bluetoothctl = "${pkgs.bluez}/bin/bluetoothctl";
      in {
        description = "Reconnect Bluetooth devices that were connected before suspend";
        wantedBy = ["sleep.target"];
        before = ["sleep.target"];
        unitConfig.StopWhenUnneeded = true;
        serviceConfig = {
          Type = "oneshot";
          RemainAfterExit = true;
          TimeoutStopSec = 60;
          ExecStart = pkgs.writeShellScript "bluetooth-reconnect-save" ''
            ${bluetoothctl} devices Connected | ${pkgs.gawk}/bin/awk '{print $2}' > ${state}
          '';
          ExecStop = pkgs.writeShellScript "bluetooth-reconnect-restore" ''
            [ -s ${state} ] || exit 0
            for _ in $(seq 20); do
              ${bluetoothctl} show | grep -q "Powered: yes" && break
              sleep 1
            done
            # Parallel keeps the worst case (20s + 3 x 12s) inside TimeoutStopSec for any number of devices.
            # bluetoothctl --timeout exits 0 even when the connect fails, so time it out externally.
            while read -r addr; do
              (
                for _ in 1 2 3; do
                  if timeout 10 ${bluetoothctl} connect "$addr" >/dev/null; then
                    echo "reconnected $addr"
                    exit 0
                  fi
                  sleep 2
                done
                echo "failed to reconnect $addr"
              ) &
            done < ${state}
            wait
            rm -f ${state}
          '';
        };
      };
      # No swap to hibernate to; suspend is driven by Noctalia's idle timeouts.
      targets = {
        hibernate.enable = false;
        hybrid-sleep.enable = false;
      };
      # Forget saved browser volumes so each session starts at the 70% default (51-browser-volume).
      user.services.wireplumber.serviceConfig.ExecStartPre =
        "-${pkgs.gnused}/bin/sed -i -E '/:application\\.name:(Firefox|Zen)=/d' %S/wireplumber/stream-properties";
    };

    services = {
      logind.settings = {
        Login = {
          IdleAction = "ignore";
          IdleActionSec = 0;
          HandlePowerKey = "suspend";
        };
      };
      pulseaudio.enable = false;
      pipewire = {
        enable = true;
        alsa.enable = true;
        pulse.enable = true;
        # A2DP only: drops the HFP/HSP headset profile (and with it every Bluetooth mic),
        # so headphones never fall back to low-quality call audio.
        wireplumber.extraConfig."51-bluetooth" = {
          "monitor.bluez.properties"."bluez5.roles" = ["a2dp_sink" "a2dp_source"];
        };
        # Fallback when WirePlumber has no stored volume; linear, 0.343 = 70% on the cubic sliders.
        extraConfig.pipewire-pulse."51-browser-volume"."pulse.rules" = [
          {
            matches = [{"application.name" = "Firefox";} {"application.name" = "Zen";}];
            actions.update-props."state.default-volume" = 0.343;
          }
        ];
        # Audio goes out the G433 USB adapter (output only); drop the NVIDIA and iGPU display audio.
        wireplumber.extraConfig."52-audio-devices"."monitor.alsa.rules" = [
          {
            matches = [
              {"device.name" = "alsa_card.pci-0000_01_00.1";}
              {"device.name" = "alsa_card.pci-0000_0c_00.1";}
            ];
            actions.update-props."device.disabled" = true;
          }
          {
            matches = [{"device.name" = "alsa_card.usb-Logitech_G433_Gaming_Headset_000000000000-00";}];
            actions.update-props."device.profile" = "output:analog-stereo";
          }
        ];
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
