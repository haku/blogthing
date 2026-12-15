{ withSystem, moduleWithSystem, inputs, ... }:
{
  flake.nixosModules.default = moduleWithSystem (perSystem@{ config, self', ... }:
  { pkgs, lib, config, ... }:
  with lib;
  let
    cfg = config.services.blogthing;
  in
  {
    options.services.blogthing = {
      enable = mkEnableOption "enable blogthing service.";

      environmentFile = mkOption {
        description = "systemd EnvironmentFile containing OPENID_CLIENT_ID and OPENID_CLIENT_SECRET.";
        type = types.path;
      };

      port = mkOption {
        description = "Port to bind to.";
        type = types.int;
      };
    };

    config = mkIf cfg.enable {
      systemd.services.blogthing = {
        after = [ "network-online.target" ];
        requires = [ "network-online.target" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          DynamicUser = true;
          EnvironmentFile = cfg.environmentFile;
          StateDirectory = "blogthing";
          ExecStart = lib.escapeShellArgs([
              "${getExe perSystem.self'.packages.blogthing}"
              "--port" cfg.port
          ]);
          Restart = "on-failure";
          RestartSec = "300";
          TimeoutStopSec = "30";
        };
      };
    };

  }
  );
}
