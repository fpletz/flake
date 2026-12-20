{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.bpletza.workstation.plymouth;
in
{
  options.bpletza.workstation.plymouth = {
    enable = lib.mkEnableOption "bootsplash";
    theme = lib.mkOption {
      type = lib.types.str;
      default = "cipherboot-neon";
      description = "Plymouth theme name.";
    };
    themePackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [
        (pkgs.cipherboot-plymouth.override { signature = config.networking.hostName; })
      ];
      defaultText = lib.literalExpression ''
        [ (pkgs.cipherboot-plymouth.override { signature = config.networking.hostName; }) ]
      '';
      description = "Packages providing the Plymouth theme.";
    };
  };

  config = lib.mkIf cfg.enable {
    boot = {
      plymouth = {
        enable = true;
        inherit (cfg) theme themePackages;
        font = "${pkgs.departure-mono}/share/fonts/otf/DepartureMono-Regular.otf";
      };

      consoleLogLevel = 0;
      kernelParams = [
        "quiet"
        "splash"
        "boot.shell_on_fail"
        "loglevel=3"
        "rd.systemd.show_status=false"
        "rd.udev.log_level=3"
      ];
      loader.timeout = lib.mkForce 0;
    };
  };
}
