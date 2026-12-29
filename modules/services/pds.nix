{ ... }:
{
  flake.nixosModules.pds =
    { config, ... }:
    let
      port = 3000;
      didPort = 18080;
      cfg = config.custom.containers.pds;
      rp-pds = config.custom.reverse-proxy.pds;
      rp-did = config.custom.reverse-proxy.pds-did;
    in
    {
      age.secrets.pds-env.rekeyFile = ../../secrets/pds-env.age;

      services.nginx = {
        enable = true;
        virtualHosts.${rp-did.domain} = {
          listen = [
            {
              addr = "127.0.0.1";
              port = didPort;
            }
          ];
          locations."= /.well-known/atproto-did".extraConfig = ''
            default_type text/plain;
            return 200 "did:plc:vaepg5fwo7pug4dbtdn2ytaw";
          '';
          locations."/".return = "404";
        };
      };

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
              PDS_HOSTNAME = rp-pds.domain;
              PDS_SERVICE_HANDLE_DOMAINS = ".cncptpr.xyz";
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
        port = port;
        domain = "pds.cncptpr.xyz";
        authentication = false;
      };

      custom.reverse-proxy.pds-did = {
        name = "ATProto DID well-known";
        port = didPort;
        domain = "cncptpr.xyz";
        authentication = false;
      };

    };
}
