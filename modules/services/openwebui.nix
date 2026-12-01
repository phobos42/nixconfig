{ pkgs-unstable, ... }:
let
  portNumber = 1399;
in
{
  services.open-webui = {
    package = pkgs-unstable.open-webui;
    enable = true;
    port = portNumber;
  };
  services.traefik-wrapper.service-definitions = builtins.listToAttrs [
    {
      name = "openwebui";
      value = {
        url = "http://127.0.0.1:${toString portNumber}";
      };
    }
  ];
}
