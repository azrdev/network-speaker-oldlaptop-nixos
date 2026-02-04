{ services, ... }:
{
  # 2026-01-31 from wiki.nixos.org/wiki/PipeWire -- persistent instance of pipewire for whole system
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    systemWide = true;
    # network access
    extraConfig.pipewire-pulse = {
      "30-network-publish" = {
        "pulse.cmd" = [
          { cmd = "load-module"; args = "module-native-protocol-tcp"; }
          { cmd = "load-module"; args = "module-zeroconf-publish"; }
        ];
      };
    };
  };
  networking.firewall.allowedTCPPorts = [ 4713 ];
}
