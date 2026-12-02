{ config, inputs, ... }:
{
  imports = with inputs.self.nixosModules; [ services-pia-openvpn ];

  services.pia-openvpn = {
    enable = true;
    configFile = config.sops.secrets.piaovpn.path;
    environmentFile = config.sops.secrets.piaenv.path;
  };

  sops.secrets = {
    piaenv = {
      sopsFile = ./pia.env;
      format = "dotenv";
      restartUnits = [ "openvpn-pia" ];
    };
    piaovpn = {
      sopsFile = ./ovpn.bin;
      format = "binary";
      restartUnits = [ "openvpn-pia" ];
    };
  };
}