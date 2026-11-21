{ pkgs, ... }:
let
  snapserver_hostname = "nas.home.arpa";
in
{
  systemd.services.snapclient-local = {
    description = "snapcast local audio playback";
    wantedBy = [ "multi-user.target" ];
    script = "${pkgs.snapcast}/bin/snapclient -h ${snapserver_hostname} --mixer hardware --player pulse";

    #wantedBy = [ "pipewire.service" ];
    #after = [ "pipewire.service" ];
  };
}
