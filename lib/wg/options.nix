{ config, lib, ... }:
{
  options = {
    wireguard = {
      ipv4prefix = lib.mkOption {
        description = ''
          site-global IPv4 prefix for wireguard addresses.
          Will be concatted with ipv4suffix.
          Use a random, private address to avoid collision with existing networks.
        '';
        type = lib.types.strMatching "[0-9.]+";
      };
      ipv4cidr = lib.mkOption {
        type = lib.types.ints.u8;
        default = 24;
      };
      ipv6prefix = lib.mkOption {
        description = ''
          IPv6 prefix for wireguard addresses.
           Will be concatted with ipv6suffix.
           Use a random, private address to avoid collision with existing networks.
        '';
        type = lib.types.strMatching "[a-z0-9:]+";
      };
      ipv6cidr = lib.mkOption {
        type = lib.types.ints.u8;
        default = 48;
      };
      server = {
        port = lib.mkOption {
          type = lib.types.ints.u16;
          default = 51820;
        };
        ipv4suffix = lib.mkOption {
          description = "unique, will be concatted with ipv4prefix";
          type = lib.types.strMatching "[0-9.]+";
        };
        ipv6suffix = lib.mkOption {
          description = "unique, will be concatted with ipv6prefix";
          type = lib.types.strMatching "[a-z0-9:]+";
        };
        publicKey = lib.mkOption {
          type = lib.types.strMatching "[0-9a-zA-Z+=/]+";
        };
      };
      clients = lib.mkOption {
        type = lib.types.attrsOf (lib.types.submodule ({ name, ... }: {
          options = {
            host = lib.mkOption {
              type = lib.types.strMatching "[a-z0-9][a-z0-9.-]+[a-z0-9]";
              default = name;
            };
            ipv4suffix = lib.mkOption {
              description = "unique, will be concatted with ipv4prefix";
              type = lib.types.strMatching "[0-9.]+";
            };
            ipv6suffix = lib.mkOption {
              description = "unique, will be concatted with ipv6prefix";
              type = lib.types.strMatching "[a-z0-9:]+";
            };
            publicKey = lib.mkOption {
              type = lib.types.strMatching "[0-9a-zA-Z+=/]+";
            };
          };
        }));
      };
    };
  };
}
