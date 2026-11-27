{ pkgs, lib, config, ... }:
let
  facebook-domain = "facebook.mautrix.${config.networking.domain}";
  instagram-domain = "instagram.mautrix.${config.networking.domain}";
  facebookAppservicePort = 29321;
  instagramAppservicePort = 29320;
  homeserverPort = 57261;
in {
  services = {
    postgresql = {
      enable = true;
      ensureDatabases = [ "mautrix-meta-facebook" "mautrix-meta-instagram" ];
      ensureUsers = [
        {
          name = "mautrix-meta-facebook";
          ensureDBOwnership = true;
        }
        {
          name = "mautrix-meta-instagram";
          ensureDBOwnership = true;
        }
      ];
    };
    mautrix-meta = {
      instances = {
        facebook = {
          enable = true;
          registerToSynapse = true;
          environmentFile = config.age.secrets."mautrix-secrets.env".path;
          settings = {
            network = {
              mode = "facebook";
            };
            homeserver = {
              address = "http://localhost:${builtins.toString homeserverPort}";
              domain = config.networking.domain;
            };
            appservice = {
              address = "http://localhost:${builtins.toString facebookAppservicePort}";
              public_address = "https://${facebook-domain}";
              hostname = "127.0.0.1";
              port = facebookAppservicePort;
              id = "facebook";
              bot = {
                username = "facebookbot";
              };
            };
            database = {
              type = "postgres";
              uri = "postgres:///mautrix-meta-facebook?host=/var/run/postgresql/";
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
              pickle_key = "$MAUTRIX_META_PICKLE_KEY";
            };
            double_puppet = {
              secrets = {
                "samgrayson.me" = "as_token:$MATRIX_DOUBLE_PUPPETTING_AS_TOKEN";
              };
            };
          };
        };
        instagram = {
          enable = true;
          registerToSynapse = true;
          environmentFile = config.age.secrets."mautrix-secrets.env".path;
          settings = {
            # See meta.yaml as example
            network = {
              mode = "instagram";
            };
            homeserver = {
              address = "http://localhost:${builtins.toString homeserverPort}";
              domain = config.networking.domain;
            };
            appservice = {
              address = "http://localhost:${builtins.toString instagramAppservicePort}";
              public_address = "https://${instagram-domain}";
              hostname = "127.0.0.1";
              port = instagramAppservicePort;
              id = "instagram";
              bot = {
                username = "instagrambot";
              };
            };
            database = {
              type = "postgres";
              uri = "postgres:///mautrix-meta-instagram?host=/var/run/postgresql/";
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
              pickle_key = "$MAUTRIX_META_PICKLE_KEY";
            };
            double_puppet = {
              secrets = {
                "samgrayson.me" = "as_token:$MATRIX_DOUBLE_PUPPETTING_AS_TOKEN";
              };
            };
          };
        };
      };
    };
  };
  systemd.services = lib.genAttrs [
    "mautrix-meta-facebook"
    "mautrix-meta-instagram"
    "mautrix-meta-facebook-registration"
    "mautrix-meta-instagram-registration"
  ] (name: {
    serviceConfig.EnvironmentFile = lib.mkForce [
      config.age.secrets."mautrix-secrets.env".path
      config.sops.templates."mautrix-pickle-keys.env".path
      config.sops.templates."mautrix-double-puppet.env".path
    ];
  });
  reverseProxy = {
    domains = {
      "${facebook-domain}" = {
        port = facebookAppservicePort;
        internalOnly = true;
      };
      "${instagram-domain}" = {
        port = instagramAppservicePort;
        internalOnly = true;
      };
    };
  };
}
