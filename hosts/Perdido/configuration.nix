{ config, pkgs, inputs, modulesPath, lib, ... }: {
  nixpkgs.config.allowUnfree = true;
  imports = with inputs.self.nixosModules; [
    (modulesPath + "/installer/scan/not-detected.nix")
    (modulesPath + "/profiles/qemu-guest.nix")
    ./hardware-configuration.nix
    ./disk-config.nix
    ./disks.nix
    ./config/sops.nix
    ./config/traefik-config.nix
    ./config/networkconfig.nix
    ./config/scrutiny.nix
    users-box
    users-deploy
    usermodules-default
    mixins-openssh
    mixins-common
    mixins-tlp
    mixins-tailscale
    profiles-docker
    profiles-zfs
    monitoring-cockpit
    # services-vaultwardenbackuptest
    services-immichdr
    ./config/zrepl-config.nix
    ./config/smb.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 30d";
  };

  nixpkgs.config.permittedInsecurePackages =
    ["docker-28.5.2" "immich-2.7.5"];


  environment.systemPackages = with pkgs; [
    curl
    gitMinimal
    wget
    powertop
    gnumake
    smartmontools
    zfs
    rsync
    pciutils
    usbutils
  ];
  system.stateVersion = "24.05";
}
