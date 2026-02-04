{ ... }:
{
  system.autoUpgrade = {
    enable = true;
    allowReboot = true;
    dates = "weekly";
  };
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 21d";
  };
}
