{ ... }:
{
  services.prometheus.exporters.node = {
    enable = true;
    listenAddress = "[::]";
    openFirewall = true;
    enabledCollectors = [ "systemd" ];
  };
}
