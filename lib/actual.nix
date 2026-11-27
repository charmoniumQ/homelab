{ config, ... }:
let
port = 19243;
host = "budget.${config.networking.domain}";
in {
  reverseProxy = {
    domains = {
      "${host}" = {
        port = port;
        internalOnly = true;
      };
    };
  };
  services = {
    actual = {
      enable = true;
      settings = {
        port = port;
        loginMethod = "openid";
        allowedLoginMethods = ["password" "openid"];
        openId = {
          "discoveryURL" = "https://keycloak.samgrayson.me/realms/home/.well-known/openid-configuration";
          "client_id" = "actualbudget";
          #"client_secret" = # TODO: incorporate this from file
          "server_hostname" = "https://keycloak.samgrayson.me/realms/home";
          "authMethod" = "openid";
        };
      };
    };
  };
  sops = {
    secrets = {
      "actual_budget/oidc_client_secret" = {
        owner = config.services.actual.user;
        group = config.services.actual.group;
      };
    };
  };
}
