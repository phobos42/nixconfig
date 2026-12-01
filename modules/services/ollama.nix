{ pkgs-unstable, ... }:
let
  portNumber = 11434;
in
{
  services.ollama = {
    package = pkgs-unstable.ollama-cuda;
    enable = true;
    environmentVariables = {
      CUDA_DEVICE_ORDER = "PCI_BUS_ID";
    };
    port = portNumber;
    home = "/mnt/storage/ollama";
    user = "ollama";
    group = "ollama";
  };
  services.traefik-wrapper.service-definitions = builtins.listToAttrs [
    {
      name = "ollama";
      value = {
        url = "http://127.0.0.1:${toString portNumber}";
      };
    }
  ];
}
