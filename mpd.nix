{ services, ... }:
let
  nas_hostname = "nas.home.arpa";
  nas_nfs_ip = "192.0.2.1";
in
{
  fileSystems."/srv/music" = {
    device = "${nas_nfs_ip}:/srv/music";
    fsType = "nfs";
    options = [ "nofail" "_netdev" "bg" ];
  };
  services.mpd = {
    enable = true;
    openFirewall = true;
    settings = {
      db_file = null;
      bind_to_address = "::";
      music_directory = "/srv/music";
      database = [ {
        plugin = "proxy";
        host = "${nas_hostname}";
      } ];
      restore_paused = "yes";
      audio_output = [ {
        name = "pipewire";
        type = "pipewire";
      } ];
    };
  };
  systemd.services.mpd = {
    after = [ "network-online.target" ];
    requires = [ "network-online.target" ];
    serviceConfig.SupplementaryGroups = [ "pipewire" ];
    unitConfig.RequiresMountsFor = [ "/srv/music" ];
  };
  networking.firewall.allowedTCPPorts = [ 6600 ];
}
