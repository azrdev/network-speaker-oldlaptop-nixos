{ services, ... }:
let
  nas_hostname = "nas.home.arpa";
  nas_nfs_ip = "192.0.2.1";
in
{
  fileSystems."/srv/music" = {
    device = "${nas_nfs_ip}:/srv/music";
    fsType = "nfs";
    options = [ "nofail" ];
  };
  services.mpd = {
    enable = true;
    dbFile = null;
    musicDirectory = "/srv/music";
    network.listenAddress = "::";
    extraConfig = ''
      database {
        plugin "proxy"
        host "${nas_hostname}"
      }
      restore_paused "yes"
      audio_output {
        name "pipewire"
        type "pipewire"
      }
    '';
  };
  systemd.services.mpd.serviceConfig.SupplementaryGroups = [ "pipewire" ];
  networking.firewall.allowedTCPPorts = [ 6600 ];
}
