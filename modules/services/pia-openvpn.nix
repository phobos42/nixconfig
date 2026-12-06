{ config, lib, pkgs, ... }:
let
  cfg = config.services.pia-openvpn;
  runtimeDirectory = "/run/pia-openvpn";
  credentialFile = "${runtimeDirectory}/credentials";
  profileFile = "${runtimeDirectory}/client.ovpn";
in
with lib;
{
  options.services.pia-openvpn = {
    enable = mkEnableOption "Private Internet Access OpenVPN client.";

    configFile = mkOption {
      type = types.path;
      description = "SOPS-managed OpenVPN client profile.";
    };

    environmentFile = mkOption {
      type = types.path;
      description = "Environment file containing PIA_USER and PIA_PASS.";
    };
  };

  config = mkIf cfg.enable {
    services.openvpn.servers.pia = {
      config = "config ${profileFile}";
      authUserPass = credentialFile;
    };

    systemd.services.openvpn-pia = {
      serviceConfig = {
        EnvironmentFile = cfg.environmentFile;
        RuntimeDirectory = "pia-openvpn";
        RuntimeDirectoryMode = "0700";
        RestartSec = "10s";
      };

      preStart = ''
        if [ -z "''${PIA_USER:-}" ] || [ -z "''${PIA_PASS:-}" ]; then
          echo "PIA_USER and PIA_PASS must be set." >&2
          exit 1
        fi

        umask 077
        printf '%s\n' "$PIA_USER" "$PIA_PASS" > ${credentialFile}
        ${pkgs.gnused}/bin/sed \
          -e '/^[[:space:]]*ncp-disable[[:space:]]*$/d' \
          -e '/^[[:space:]]*auth-user-pass[[:space:]]*$/d' \
          ${cfg.configFile} > ${profileFile}
        printf '\nroute-nopull\n' >> ${profileFile}
      '';
    };
  };
}