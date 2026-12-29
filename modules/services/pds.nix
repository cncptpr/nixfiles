{ ... }:
{
  flake.nixosModules.pds =
    { config, ... }:
    let
      port = 3000;
      cfg = config.custom.containers.pds;
      rp = config.custom.reverse-proxy.pds;
    in
    {
      age.secrets.pds-env.rekeyFile = ../../secrets/pds-env.age;

      custom.containers.pds = {
        allowPorts = [ port ];

        mounts = {
          data = {
            local = "/var/lib/pds";
            host = "/mass/data/pds";
          };

          secrets = {
            local = "/run/secrets/pds-env";
            host = config.age.secrets.pds-env.path;
            isReadOnly = true;
          };
        };

        module = { ... }: {
          services.bluesky-pds = {
            enable = true;
            settings = {
              PDS_HOSTNAME = rp.domain;
              PDS_SERVICE_HANDLE_DOMAINS = ".xyz";
              PDS_PORT = port;
              PDS_DATA_DIRECTORY = cfg.mounts.data.local;
            };
            environmentFiles = [ cfg.mounts.secrets.local ];
            pdsadmin.enable = true;
          };
        };
      };

      ensureDirs.dirs.${cfg.mounts.data.host} = {
        user = "root";
        group = "root";
      };

      custom.reverse-proxy.pds = {
        name = "ATProto PDS";
        url = cfg.localAddress;
        inherit port;
        domain = "pds.cncptpr.xyz";
        authentication = false;
      };

      custom.reverse-proxy.pds-cncptpr = {
        name = "ATProto PDS cncptpr";
        url = cfg.localAddress;
        inherit port;
        domain = "cncptpr.pds.cncptpr.xyz";
        authentication = false;
      };
    };
}
