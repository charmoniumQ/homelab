{ pkgs, ... }: {
  environment = {
    systemPackages = [
      pkgs.at
      pkgs.lm_sensors

      # essential to already have in case you run out of disk space (and can't do nix shell)
      pkgs.gdu
    ];
  };
}
