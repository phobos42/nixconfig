{ config, inputs, ... }:

let
  piaInterface = config.services.pia-vpn.interface;
in
{
  imports = with inputs.self.nixosModules; [ services-pia-vpn ];
  services = {
    pia-vpn = {
      enable = false;
      certificateFile = "${config.sops.secrets.piacert.path}";
      environmentFile = "${config.sops.secrets.piaenv.path}";
      portForward = {
        enable = false;
        # script = ''
        #   ${pkgs.transmission}/bin/transmission-remote --port $port || true
        # '';
      };
      maxLatency = 0.5;
      blacklistedHosts = [
        "Server-11697-3a"
      ];
      region = "US Chicago";
    };
  };
  sops.secrets = {
    piaenv = {
      sopsFile = ./pia.env;
      format = "dotenv";
      restartUnits = [ "pia-vpn" ];
    };
    piacert = {
      sopsFile = ./piacert.bin;
      format = "binary";
      restartUnits = [ "pia-vpn" ];
    };
  };
}
