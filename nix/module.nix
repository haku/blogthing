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

      environment = mkOption {
        type = types.listOf types.str;
      };

      environmentFile = mkOption {
        description = "systemd EnvironmentFile containing OPENID_CLIENT_ID and OPENID_CLIENT_SECRET.";
        type = types.path;
      };
    };

    config = mkIf cfg.enable {
      users = {
        groups.blogthing = {};
        users.blogthing = {
          isSystemUser = true;
          group = "blogthing";
        };
      };

      services.postgresql = {
        enable = true;
        ensureDatabases = [ "blogthing" ];
        ensureUsers = [
          {
            name = "blogthing";
            ensureDBOwnership = true;
          }
        ];
      };

      systemd.services.blogthing = {
        after = [ "network-online.target" ];
        requires = [ "network-online.target" ];
        wantedBy = [ "default.target" ];
        serviceConfig = {
          DynamicUser = true;
          Environment = cfg.environment;
          EnvironmentFile = cfg.environmentFile;
          StateDirectory = "blogthing";
          ExecStart = lib.escapeShellArgs([
              "${getExe perSystem.self'.packages.blogthing}"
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
