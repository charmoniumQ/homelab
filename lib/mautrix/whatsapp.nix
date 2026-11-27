{ config, lib, pkgs, ... }:
let
  domain = "whatsapp.mautrix.samgrayson.me";
  homeserverPort = 57261;
  appservicePort = 29318;
  user = "mautrix-whatsapp";
in {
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
    mautrix-whatsapp = {
      enable = true;
      registerToSynapse = true;
      environmentFile = config.age.secrets."mautrix-secrets.env".path;
      settings = {
        homeserver = {
          address = "http://localhost:${builtins.toString homeserverPort}";
          domain = config.networking.domain;
        };
        appservice = {
          address = "http://localhost:${builtins.toString appservicePort}";
          hostname = "127.0.0.1";
          port = appservicePort;
          public_address = "https://${domain}";
        };
        database = {
          type = "postgres";
          uri = "postgres:///${user}?host=/var/run/postgresql/";
        };
        public_media = {
          enabled = true;
        };
        bridge = {
          permissions = {
            "*" = "relay";
            "${config.networking.domain}" = "user";
            "@admin:${config.networking.domain}" = "admin";
          };
        };
        encryption = {
          allow = true;
          default = true;
          pickle_key = "$MAUTRIX_WHATSAPP_PICKLE_KEY";
        };
        double_puppet = {
          secrets = {
            "samgrayson.me" = "as_token:$MATRIX_DOUBLE_PUPPETTING_AS_TOKEN";
          };
        };
      };
    };
  };
  systemd.services.mautrix-whatsapp.serviceConfig.EnvironmentFile = lib.mkForce [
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
