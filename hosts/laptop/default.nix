{ config, lib, pkgs, disko, nixos-hardware, benchexec-nixpkgs, ... }:
{
  imports = [
    disko.nixosModules.disko
    nixos-hardware.nixosModules.framework-11th-gen-intel
    ./hardware-configuration.nix
    ./disko.nix
    ../../lib/agenix.nix
    # TODO: Why is Nix store filling up if we have automatic maintenance?
    ../../lib/automaticMaintenance.nix
    ../../lib/benchmarking.nix
    ../../lib/desktop/generic.nix
    ../../lib/desktop/gnome.nix
    # ../../lib/desktop/kde.nix
    # ../../lib/desktop/lxqt.nix
    ../../lib/desktop/hyprland.nix
    ../../lib/deployment.nix
    # ../../lib/fprint.nix
    ../../lib/laptop.nix
    ../../lib/cli.nix
    ../../lib/locale.nix
    ../../lib/podman.nix
    ../../lib/docker.nix
    ../../lib/fwupd.nix
    ../../lib/nixConf.nix
    ../../lib/pia.nix
    ../../lib/piv-auth.nix
    ../../lib/printing.nix
    ../../lib/virtualbox.nix
    ../../lib/sound.nix
    ../../lib/desktop/swaylock.nix
    ../../lib/ssh.nix
    ../../lib/sysadmin.nix
    ../../lib/sysrq.nix
    ../../lib/wg/options.nix
    ../../lib/wg/client.nix
    # ../../lib/tracing.nix # enable temporarily with `sudo sysctl -w kernel.perf_event_paranoid=1
  ];

  #hardware.framework.enableKmod = false; # TODO: delete
  # https://github.com/NixOS/nixos-hardware/issues/2078
  # https://github.com/NixOS/nixpkgs/issues/575192

  deployment = {
    sudo = true;
    hostName = "localhost";
  };

  # Allow aarch64 builds to run natively on cloud-server instead of local binfmt.
  nix = {
    distributedBuilds = true;
    buildMachines = [
      {
        hostName = "cloud.samgrayson.me";
        sshUser = "sysadmin";
        protocol = "ssh-ng";
        system = "aarch64-linux";
        sshKey = "/home/sam/.ssh/id_ed25519";
        # base64 -w0 of the cloud-server SSH host public key
        publicHostKey = "c3NoLWVkMjU1MTkgQUFBQUMzTnphQzFsWkRJMU5URTVBQUFBSU02d284TEtXMVVxYUNDcmFkY0NRcTl4cktUQWtyNExuK1ZNaE5vczQ1TTc=";
        maxJobs = 8;
        supportedFeatures = [ "big-parallel" ];
      }
    ];
    settings = {
      builders-use-substitutes = true;
    };
  };

  networking = {
    firewall = {
      enable = true;
    };
    enableIPv6 = true;
    networkmanager = {
      plugins = with pkgs; [
        networkmanager-openvpn
      ];
    };
  };

  hardware = {
    flipperzero = {
      enable = true;
    };
  };

  sysadmin = {
    username ="sam";
    email = "sam@samgrayson.me";
    hashedPassword = "$y$j9T$/QW6l0na0zrPG8D4VaR9c.$X43GGx58NS.BZyLLlL0gD9pNoKMn5ERiums7.KRTWX";
  };

  users = {
    users = {
      sam = {
        shell = pkgs.zsh;
        extraGroups = [ "dialout" ];
      };
    };
  };

  programs = {
    zsh = {
      enable = true;
    };
    benchexec = {
      enable = true;
      users = [ "sam" ];
    };
  };

  automaticMaintenance = {
    enable = false;
  };

  boot = {
    binfmt = {
      emulatedSystems = ["aarch64-linux"];
    };
  };

  programs = {
    mepo = {
      enable = true;
    };
  };
  services = {
    fprintd = {
      enable = false;
    };
    geoclue2 = {
      enable = true;
      enableWifi = true;
    };
    pia = {
      authUserPassFile = config.age.secrets.pia-auth-user-pass.path;
      enable = true;
    };
  };

  # Suppress error when switching
  # https://discourse.nixos.org/t/nixos-rebuild-switch-upgrade-networkmanager-wait-online-service-failure/30746
  systemd = {
    services = {
      NetworkManager-wait-online = {
        serviceConfig = {
          ExecStart = [ "" "${pkgs.networkmanager}/bin/nm-online -q" ];
        };
      };
    };
  };

  age = {
    secrets = {
      pia-auth-user-pass = {
        file = ../../secrets/pia-auth-user-pass.age;
      };
    };
  };
}
