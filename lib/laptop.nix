{ pkgs, ... }: {
  services = {
    logind = {
      lidSwitch = "suspend";
      powerKey = "hibernate";
    };
  };
}
