{ self }:
{ config, lib, pkgs, ... }:
let
  cfg = config.programs.gamepad-osk;
in
{
  options.programs.gamepad-osk = {
    enable = lib.mkEnableOption "gamepad-osk, a gamepad-controlled on-screen keyboard";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      description = "The gamepad-osk package to use.";
    };

    users = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "alice" ];
      description = ''
        Users to add to the `input` (read the controller) and `uinput`
        (inject keys) groups. Log out and back in after changing this.
      '';
    };

    autostart = lib.mkEnableOption ''
      a systemd user service that runs `gamepad-osk --daemon` with the graphical session.
      If your Hyprland session does not start graphical-session.target,
      use `exec-once = gamepad-osk --daemon` in hyprland.conf instead
    '';
  };

  config = lib.mkIf cfg.enable {
    # Loads the uinput module and creates the `uinput` group + udev rule.
    hardware.uinput.enable = true;

    environment.systemPackages = [ cfg.package ];

    users.users = lib.genAttrs cfg.users (_: {
      extraGroups = [ "input" "uinput" ];
    });

    systemd.user.services.gamepad-osk = lib.mkIf cfg.autostart {
      description = "gamepad-osk - Gamepad on-screen keyboard";
      wantedBy = [ "graphical-session.target" ];
      partOf = [ "graphical-session.target" ];
      after = [ "graphical-session.target" ];
      serviceConfig = {
        ExecStart = "${cfg.package}/bin/gamepad-osk --daemon";
        Restart = "on-failure";
        RestartSec = 5;
      };
    };
  };
}
