{ config, lib, ... }:
let
  cfg = config.wireguard;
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
      interfaces = {
        wg0 = {
          allowedUDPPorts = [ 53 ];
          allowedTCPPorts = [ 53 ];
        };
      };
    };
    wireguard = {
      interfaces = {
        # "wg0" is the network interface name. You can name the interface arbitrarily.
        wg0 = {
          # Determines the IP address and subnet of the server's end of the tunnel interface.
          ips = [
            "${cfg.ipv4prefix}${cfg.server.ipv4suffix}/${builtins.toString cfg.ipv4cidr}"
            "${cfg.ipv6prefix}${cfg.server.ipv6suffix}/${builtins.toString cfg.ipv6cidr}"
          ];

          # The port that WireGuard listens to. Must be accessible by the client.
          listenPort = cfg.server.port;

          # Path to the private key file.
          privateKeyFile = "/etc/wireguard-private-key";
          generatePrivateKeyFile = true;

          peers = lib.mapAttrsToList (name: value: {
            publicKey = value.publicKey;

            allowedIPs = [
              "${cfg.ipv4prefix}${value.ipv4suffix}/32"
              "${cfg.ipv6prefix}${value.ipv6suffix}/128"
            ];
          }) cfg.clients;
        };
      };
    };
  };
  services = {
    unbound = {
      enable = true;
      settings = {
        server = {
          interface = [
            "127.0.0.1"
            "::1"
            "${cfg.ipv4prefix}${cfg.server.ipv4suffix}"
            "${cfg.ipv6prefix}${cfg.server.ipv6suffix}"
          ];
          access-control = [
            "127.0.0.1/32 allow"
            "::1/128 allow"
            "${cfg.ipv4prefix}${cfg.server.ipv4suffix}/${builtins.toString cfg.ipv4cidr} allow"
            "${cfg.ipv6prefix}${cfg.server.ipv6suffix}/${builtins.toString cfg.ipv6cidr} allow"
            "0.0.0.0/0 refuse"
            "::/0 refuse"
          ];

          # Private DNS overrides
          # https://unbound.docs.nlnetlabs.nl/en/latest/manpages/unbound.conf.html#unbound-conf-local-zone-type-transparent
          local-zone = [
            "${config.networking.domain}. transparent"
          ];
          local-data = lib.concatMap (domain: [
            "\"${domain}. A ${cfg.ipv4prefix}${cfg.server.ipv4suffix}\""
            "\"${domain}. AAAA ${cfg.ipv6prefix}${cfg.server.ipv6suffix}\""
          ]) (lib.unique config.dns.privateLocalDomains);
        };
      };
    };
  };
}
