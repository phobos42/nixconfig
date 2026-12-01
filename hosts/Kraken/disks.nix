{ ... }:
{
  boot.zfs.extraPools = [ "tank" ];
  fileSystems."/mnt/storage" = {
    device = "/dev/disk/by-uuid/85e2be8e-e49f-49a3-bbe2-37c568d35f29";
    fsType = "ext4";
    options = [
      "defaults"
      "nofail"
    ];
  };
}
