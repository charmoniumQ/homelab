{ config, lib, pkgs, ... }:
let
  domain = "telegram.mautrix.${config.networking.domain}";
  homeserverPort = 57261;
  appservicePort = 29317;
  user = "mautrix-telegram";
in {
  nixpkgs = {
    config = {
      permittedInsecurePackages = [
        "olm-3.2.16"
      ];
    };
  };
  services = {
    postgresql = {
      enable = true;
      ensureDatabases = [ user ];
      ensureUsers = [
        {
          name = user;
          ensureDBOwnership = true;
        }
      ];
    };
    mautrix-telegram = {
      enable = true;
      registerToSynapse = true;
      environmentFile = config.age.secrets."mautrix-secrets.env".path;
      # https://github.com/mautrix/telegram/blob/master/mautrix_telegram/example-config.yaml
      settings = {
        homeserver = {
          address = "http://localhost:${builtins.toString homeserverPort}";
          domain = config.networking.domain;
        };
        appservice = {
          address = "http://localhost:${builtins.toString appservicePort}";
          hostname = "127.0.0.1";
          port = appservicePort;
          database = "postgres:///mautrix-meta?host=/var/run/postgresql/";
          public = {
            prefix = "";
            external = "https://${domain}";
          };
        };
        bridge = {
          permissions = {
            "*" = "relay";
            "${config.networking.domain}" = "full";
            "@admin:{conig.networking.domain}" = "admin";
          };
        };
        double_puppet = {
          secrets = {
            "samgrayson.me" = "as_token:$MATRIX_DOUBLE_PUPPETTING_AS_TOKEN";
          };
        };
        encryption = {
          allow = true;
          default = true;
          require = false;
          pickle_key = "$MAUTRIX_TELEGRAM_PICKLE_KEY";
        };
      };
    };
  };
  systemd.services.mautrix-telegram.serviceConfig.EnvironmentFile = lib.mkForce [
    config.age.secrets."mautrix-secrets.env".path
    config.sops.templates."mautrix-pickle-keys.env".path
    config.sops.templates."mautrix-double-puppet.env".path
  ];
  reverseProxy = {
    domains = {
      "${domain}" = {
        port = appservicePort;
        internalOnly = true;
      };
    };
  };
}
