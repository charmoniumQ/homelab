{ config, lib, ... }: {
  networking = {
    domain = "samgrayson.me";
  };
  wireguard = {
    ipv6prefix = "fd56:2339:ee29";
    ipv4prefix = "10.249.46";
    server = {
      ipv4suffix = ".1";
      ipv6suffix = "::1";
      publicKey = "B6h01ar1ykKKT6ilj8i8eXsZIinsE4S/1vapxSRKATw=";
    };
    clients = {
      laptop = {
        ipv4suffix = ".2";
        ipv6suffix = "::2";
        publicKey = "8ZWtiYXx6gRHFjVXMw4JyYiK4EbqH5SEznqUA5KL40k=";
      };
      sams-pixel-4 = {
        ipv4suffix = ".3";
        ipv6suffix = "::3";
        publicKey = "e3x62VmnK+ZK5NExwbXYeFETrRuLjzcNDr6UnJP0GEU=";
      };
      # kts-laptop = {
      #   ipv4suffix = ".4";
      #   ipv6suffix = "::4";
      # };
      # kts-pixel-4 = {
      #   ipv4suffix = ".5";
      #   ipv6suffix = "::5";
      # };
      # kts-pixel-8 = {
      #   ipv4suffix = ".6";
      #   ipv6suffix = "::6";
      # };
    };
  };
  sysadmin = {
    email = "sam+acme@samgrayson.me";
    sshKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIP5wkgmvprQC0v8p4UfmRDosFwqA8Sq4suRhLa/bC5YO JuiceSSH"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGlV+zu9Fgj2Hsg7CIpoQxbPJTWxrasJ/Cy25Wg5pyxX sam@katherine-XPS-13-9350"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIH/7TzK2DDclyCe01RptAXD/p5aForn9V84iCzVeFmMw sam@laptop"
    ];
  };
  time = {
    timeZone = lib.mkForce "America/Chicago";
  };
  locale = {
    unit_system = lib.mkDefault "us_customary";
    country = lib.mkDefault "US";
    lang = lib.mkDefault "en-US";
  };
} # // lib.attrsets.optionalAttrs config.wifi {
#   networking = {
#     networkmanager = {
#       ensureProfiles = {
#         environmentFiles = [ config.age.secrets.wifi-env-file.path ];
#         profiles = {
#           home-wifi = {
#             id = "$home_wifi_ssid";
#             type = "wifi";
#             mode = "infrastructure";
#             ssid = "$home_wifi_ssid";
#             auth-alg = "open";
#             key-mgmt = "wpa-psk";
#             psk = "$home_wifi_password";
#           };
#         };
#       };
#     };
#   };
#   age = {
#     secrets = {
#       wifi-env-file = {
#         file = ../secrets/wifi-env-file.age;
#       };
#     };
#   };
# }
