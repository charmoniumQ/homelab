{ config, lib, pkgs, disko, modulesPath, ... }:
let
  secrets = config.age.secrets;
in {
  imports = [
    disko.nixosModules.disko
    (modulesPath + "/profiles/qemu-guest.nix")
    ./disko.nix
    ./hardware-configuration.nix
    ../../lib/actual.nix
    ../../lib/agenix.nix
    ../../lib/automaticMaintenance.nix
    ../../lib/backups.nix
    ../../lib/caddy.nix
    ../../lib/cli.nix
    ../../lib/dawarich.nix
    ../../lib/dns.nix
    ../../lib/deployment.nix
    ../../lib/dyndns.nix
    ../../lib/externalSmtp.nix
    ../../lib/fail2ban.nix
    #../../lib/grafana.nix
    #../../lib/grocy.nix
    #../../lib/garage.nix
    # ../../lib/jupyter.nix
    ../../lib/keycloak.nix
    ../../lib/locale.nix
    #../../lib/loki.nix
    # ../../lib/matomo.nix
    ../../lib/matrix.nix
    ../../lib/mautrix/secrets.nix
    ../../lib/mautrix/discord.nix
    ../../lib/mautrix/double-puppetting.nix
    ../../lib/mautrix/gmessages.nix
    # ../../lib/mautrix/hookshot.nix
    ../../lib/mautrix/meta.nix
    ../../lib/mautrix/signal.nix
    ../../lib/mautrix/slack.nix
    ../../lib/mautrix/telegram.nix
    ../../lib/mautrix/whatsapp.nix
    ../../lib/mysql.nix
    ../../lib/networkedNode.nix
    ../../lib/nextcloud.nix
    ../../lib/nixConf.nix
    ../../lib/ntfy.nix
    #../../lib/onlyoffice.nix
    #../../lib/collabora.nix
    ../../lib/runtimeTests.nix
     ../../lib/paperless.nix
    #../../lib/plex.nix
    ../../lib/postgres.nix
    # ../../lib/plausible.nix
    #../../lib/prometheus.nix
    #../../lib/promtail.nix
    ../../lib/reverseProxy.nix
    ../../lib/restricted-ssh-user.nix
    ../../lib/sops.nix
    ../../lib/ssh.nix
    ../../lib/sysrq.nix
    ../../lib/sysadmin.nix
    ../../lib/sysadmin.nix
    ../../lib/vaultwarden.nix
    ../../lib/wg/options.nix
    ../../lib/wg/server.nix

    # providers
    # ../../contracts/dns/namecheap-client.nix

  ];

  users = {
    users = {
      restricted-ssh-user = {
        openssh = {
          authorizedKeys = {
            keys = [
              "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK5Ra/Ps/WkyBfU6u5UIo8qLGHzeNP09C6wWvraEhyMq"
            ] ++ config.sysadmin.sshKeys;
          };
        };
      };
    };
  };
  deployment = {
    sudo = true;
    hostName = "cloud.samgrayson.me";
  };
  sysadmin = {
    hashedPassword = "$y$j9T$QfgpfZwUTsKsyhHUh71aD1$o9OuIHMYXkbUGOFbDaUOouJpnim9aRrX2YmQPYo.N67";
  };
  externalSmtp = {
    enable = true;
    security = "ssl";
    authentication = true;
    passwordFile = config.age.secrets.smtpPass.path;
    host = "mail.runbox.com";
    port = 465;
    fromUser = "sam";
    fromDomain = "samgrayson.me";
    tests = {
      enable = false;
    };
  };
  automaticMaintenance = {
    enable = true;
    weeklyTime = "Sat 03:00:00";
    dailyTime = "02:30:00";
    randomizedDelay = "4h";
  };
  networking = {
    enableIPv6 = true;
  };
  dns = {
    privateLocalDomains = [
      "ssh.${config.networking.domain}"
    ];
    localDomains = [
      "dns.${config.networking.domain}"
      "wireguard.${config.networking.domain}"
    ];
  };
  services = {
    keycloak = {
      database = {
        passwordFile = config.age.secrets.keycloak-postgres.path;
      };
    };
    garage = {
      environmentFile = config.age.secrets.garage-env.path;
    };
    caddy = {
      enable = true;
      virtualHosts = {
        "home-assistant.samgrayson.me" = {
          extraConfig = ''
            reverse_proxy https://home-assistant2.samgrayson.me {
                header_up Host {upstream_hostport}
            }
          '';
        };
      };
    };
    prometheus = {
      enable = lib.trivial.warn "Fix this when prometheus blackbox is restored" false;
    };
    grafana = {
      enable = false;
      # TODO: make alerting-contact-points.json private
    };
    nextcloud = {
      enable = true;
      package = pkgs.nextcloud35;
      hostName = "nextcloud.samgrayson.me";
    };
    jupyter = {
      enable = lib.trivial.warn "Fix this later" false;
    };
    vaultwarden = {
      enable = true;
      domain = "vaultwarden.samgrayson.me";
    };
    home-assistant = {
      enable = false;
      # hostname = "home-assistant2.samgrayson.me";
      # secretsYaml = config.age.secrets.homeAssistantSecretsYaml.path;
      # zigbee2mqttSecretsYaml = config.age.secrets.zigbee2mqttSecretsYaml.path;
    };
    plausible = {
      server = {
        secretKeybaseFile = config.age.secrets.plausible-secret-key.path;
      };
    };
    dyndns = {
      protocol = "namecheap";
      server = "dynamicdns.park-your-domain.com";
      passwordFile = config.age.secrets.namecheapPassword.path;
    };
    matrix-synapse = {
      extraConfigFiles = [
        config.age.secrets.synapse-registration.path
      ];
    };
  };
  environment = {
    systemPackages = [
      pkgs.rsync
      pkgs.speedtest-go
      pkgs.mtr
      pkgs.gdu
      pkgs.rclone
      pkgs.emacs
    ];
  };
  backups = {
    enable = false;
    enableTimers = false;
    passwordFile = config.age.secrets.resticPassword.path;
    environmentFile = config.age.secrets.resticEnvironmentFile.path;
    remoteRepo = "b2:charmonium-backups:home-server";
  };
  age = {
    secrets = {
      smtpPass = {
        file = ../../secrets/smtp-pass.age;
        group = "smtp";
        mode = "0440";
      };
      plausible-secret-key = {
        file  = ../../secrets/plausible-secret-key.age;
      };
      synapse-registration = {
        file = ../../secrets/synapse-registration.age;
        owner = "matrix-synapse";
        group = "matrix-synapse";
      };
      namecheapPassword = {
        file = ../../secrets/namecheapPassword.age;
      };
      resticPassword = {
        file = ../../secrets/resticPassword.age;
      };
      resticEnvironmentFile = {
        file = ../../secrets/restic.env.age;
      };
      keycloak-postgres = {
        file = ../../secrets/keycloak-postgres.age;
        owner = "keycloak";
        group = "keycloak";
      };
      garage-env = {
        file = ../../secrets/garage-env.age;
      };
      "mautrix-secrets.env" = {
        file = ../../secrets/mautrix-secrets.env.age;
        owner = "matrix-synapse";
        group = "matrix-synapse";
      };
    } // lib.attrsets.optionalAttrs config.services.home-assistant.enable {
      homeAssistantSecretsYaml = {
        file = ../../secrets/home-assistant-secrets.yaml.age;
        owner = config.users.users.hass.name;
        group = config.users.users.hass.group;
      };
    };
  };
}
