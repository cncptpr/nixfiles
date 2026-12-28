{ ... }:
{
  flake.nixosModules.memos =
    { config, ... }:
    let
      port = 5230;
      cfg = config.custom.containers.memos;
      rp = config.custom.reverse-proxy.memos;
    in
    {
      custom.containers.memos = {
        allowTCPPorts = [ port ];

        mounts.data = {
          local = "/var/lib/memos/";
          host = "/mass/data/memos/";
        };

        module = { config, lib, ... }: {
          services.memos = {
            enable = true;
            dataDir = cfg.mounts.data.local;
            settings = {
              MEMOS_MODE = "prod";
              MEMOS_ADDR = "0.0.0.0";
              MEMOS_PORT = toString port;
              MEMOS_DATA = cfg.mounts.data.local;
              MEMOS_INSTANCE_URL = "https://${rp.domain}/";
            };
          };
        };
      };

      custom.reverse-proxy.memos = {
        name = "Memos";
        url = cfg.localAddress;
        port = port;
        domain = "memos.cncptpr.xyz";
        authentication = true;
      };

      # TODO: Add uid/gid support to ensureDirs
      # ensureDirs.dirs."${cfg.mounts.data.host}" = {
      #   user = "999";
      #   group = "999";
      # };

    };
}
