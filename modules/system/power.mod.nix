{...}: {
  # Power profiles exposed over D-Bus and applied through the firmware's
  # platform_profile (low-power, balanced, performance). The IdeaPad's Fn
  # profile key changes the EC state directly, which power-profiles-daemon
  # never notices, so shells tracking it (DMS) miss keyboard changes. The
  # ideapad driver broadcasts a platform-profile change uevent on EC writes
  # (verified on this machine), so the udev rule below fires the resync
  # service exactly when the firmware profile moves, and the multi-user
  # start covers drift left over from before the boot.
  flake.nixosModules.power = {lib, pkgs, ...}: {
    services.power-profiles-daemon.enable = true;

    systemd.services.ppd-resync = {
      description = "Re-sync power-profiles-daemon with the firmware profile";
      after = ["power-profiles-daemon.service"];
      wants = ["power-profiles-daemon.service"];
      wantedBy = ["multi-user.target"];
      path = [pkgs.coreutils pkgs.systemd];
      serviceConfig = {
        Type = "oneshot";
        ConditionPathExists = "/sys/firmware/acpi/platform_profile";
      };
      script = /* bash */ ''
        case "$(cat /sys/firmware/acpi/platform_profile)" in
          low-power) profile=power-saver ;;
          balanced) profile=balanced ;;
          performance) profile=performance ;;
          *) exit 0 ;;
        esac
        current=$(busctl get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile 2>/dev/null || true)
        if [ "$current" != "s \"$profile\"" ]; then
          busctl set-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile s "$profile" 2>/dev/null || true
        fi
      '';
    };

    # The uevent fires per EC profile change; the resync script only writes
    # on divergence, so repeated events are free.
    services.udev.extraRules = ''
      ACTION=="change", SUBSYSTEM=="platform-profile", RUN+="${lib.getExe' pkgs.systemd "systemctl"} --no-block start ppd-resync.service"
    '';
  };
}
