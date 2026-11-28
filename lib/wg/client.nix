{ config, lib, pkgs, ... }:
let
  cfg = config.wireguard;
  client = config.wireguard.clients.${config.networking.hostName};
in {
  # enable NAT
  networking = {
    nat = {
      enable = true;
      # this is host-specific so should be set by hosts/*.nix
      #externalInterface = "eth0";
      internalInterfaces = [ "wg0" ];
    };
    firewall = {
      allowedUDPPorts = [ cfg.server.port ];
    };
    wireguard = {
      interfaces = {
        # "wg0" is the network interface name. You can name the interface arbitrarily.
        wg0 = {
          # Determines the IP address and subnet of the server's end of the tunnel interface.
          ips = [
            "${cfg.ipv4prefix}${client.ipv4suffix}/32"
            "${cfg.ipv6prefix}${client.ipv6suffix}/128"
          ];

          # Path to the private key file.
          #
          # Note: The private key can also be included inline via the privateKey option,
          # but this makes the private key world-readable; thus, using privateKeyFile is
          # recommended.
          privateKeyFile = "/etc/wireguard-private-key";
          generatePrivateKeyFile = true;

          peers = [
            {
              publicKey = cfg.server.publicKey;
              endpoint = "wireguard.${config.networking.domain}:${builtins.toString cfg.server.port}";
              allowedIPs = [
                "${cfg.ipv4prefix}${cfg.server.ipv4suffix}/32"
                "${cfg.ipv6prefix}${cfg.server.ipv6suffix}/128"
              ];
              persistentKeepalive = 25;
            }
          ];

          # NetworkManager owns /etc/resolv.conf on the laptop, so the
          # systemd-networkd DNS setting below is not enough there.
          # postSetup = lib.optionalString config.networking.networkmanager.enable ''
          #   printf 'nameserver ${cfg.ipv4prefix}${cfg.server.ipv4suffix}\nnameserver ${cfg.ipv6prefix}${cfg.server.ipv6suffix}\n' \
          #     | ${pkgs.openresolv}/bin/resolvconf -a wg0 -m 0 -x
          # '';
          # postShutdown = lib.optionalString config.networking.networkmanager.enable ''
          #   ${pkgs.openresolv}/bin/resolvconf -d wg0 -f
          # '';
        };
      };
    };
  };
}
