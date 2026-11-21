{
  pkgs,
  services,
  config,
  ...
}:
let
  spotifyd_port = 16274;  # got a random number once

  # get nixpkgs unstable, because 25.11 stable only has the broken spotifyd 0.4.1
  # https://wiki.nixos.org/wiki/FAQ#How_can_I_install_a_package_from_unstable_while_remaining_on_the_stable_channel.3F
  unstable = import <nixos-unstable> {
    config = config.nixpkgs.config;
  };
in
{
  nixpkgs.overlays = [
    (self: super: {
       spotifyd = unstable.spotifyd;
    })
  ];

  services.spotifyd = {
    enable = true;
    settings.global = {
      backend = "pulseaudio";
      device_name = "nosonos";
      zeroconf_port = spotifyd_port;
      use_mpris = false;  # TODO: full local control w/o spotify app. needs D-Bus
      initial_volume = 70;
      on_song_change_hook = pkgs.writeScript "mpc-pause" ''${pkgs.mpc}/bin/mpc --quiet pause'';
    };
  };
  systemd.services.spotifyd.serviceConfig.SupplementaryGroups = [ "pipewire" ];
  networking.firewall.allowedTCPPorts = [ spotifyd_port ];

  systemd.services.spotifyd-restart-on-sleep = {
    # why: https://github.com/Spotifyd/spotifyd/issues/573
    # how: https://bbs.archlinux.org/viewtopic.php?id=183447
    enable = true;
    description = "Restart spotifyd on suspend/resume, because its connections error out on next use";
    after = [ "suspend.target" ];
    wantedBy = [ "suspend.target" ];
    script = ''${pkgs.systemd}/bin/systemctl --no-block restart spotifyd.service'';
  };
}
