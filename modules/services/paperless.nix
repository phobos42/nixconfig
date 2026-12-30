{ config, ... }:
let portNumber = 28981;
in {
  services.paperless = {
    enable = true;
    consumptionDirIsPublic = true;
    environmentFile = "${config.sops.secrets.paperlessenv.path}";
    dataDir = "/tank/shack/cloud/paperless";
    settings = {
        PAPERLESS_CONSUMER_IGNORE_PATTERN = [
          ".DS_STORE/*"
          "desktop.ini"
        ];
        PAPERLESS_OCR_LANGUAGE = "eng";
        PAPERLESS_OCR_USER_ARGS = {
          optimize = 1;
          pdfa_image_compression = "lossless";
        };
      };
  };
  services.traefik-wrapper.service-definitions = builtins.listToAttrs [
    {
      name = "paperless";
      value = {
        url = "http://127.0.0.1:${toString portNumber}";
        public = true;
      };
    }
  ];
  sops.secrets = {
    paperlessenv = {
      sopsFile = ./paperless.env;
      format = "dotenv";
      restartUnits = [ "paperless-web" ];
    };
  };
}