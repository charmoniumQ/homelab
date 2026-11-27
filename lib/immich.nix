{
  config
, ...
}:
let
  domain = "immich.${config.networking.domain}";
  cfg = config.services.immich;
in {
  services = {
    immich = {
      enable = true;
      redis = {
        enable = true;
      };
      database = {
        enable = true;
        createDB = true;
      };
      machine-learning = {
        enable = true;
      };
      settings = {
        server = {
          externalDomain = "https://${domain}";
        };
      };
    };
    # https://github.com/dubrowin/Immich-backed-by-S3
    immich-public-proxy = {
      enable = true;
      immichUrl = "localhost:${cfg.port}";
    };
    reverseProxy = {
      domains = {
        "${domain}" = {
          port = cfg.port;
          internalOnly = true;
        };
      };
    };
  };
}
