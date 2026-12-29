{ inputs, ... }:
{
  flake.nixosModules.tangledKnot =
    { config, ... }:
    let
      httpPort = 5555;
      sshPort = 2222;
      cfg = config.custom.containers.tangled-knot;
      rp = config.custom.reverse-proxy.tangledKnot;
    in
    {
      age.secrets.knot-env.rekeyFile = ../../secrets/knot-env.age;

      custom.containers.tangled-knot = {
        hostname = "tangled-knot";
        allowTCPPorts = [
          httpPort
          sshPort
        ];

        mounts = {
          data = {
            local = "/var/lib/knot";
            host = "/mass/data/knot";
          };
          secrets = {
            local = "/run/secrets/knot-env";
            host = config.age.secrets.knot-env.path;
            isReadOnly = true;
          };
        };

        module = { ... }: {
          imports = [ inputs.tangled.nixosModules.knot-rs ];

          services.tangled.knot-rs = {
            enable = true;
            environmentFile = cfg.mounts.secrets.local;
            settings = {
              server = {
                hostname = rp.domain;
                admins = [ "did:plc:vaepg5fwo7pug4dbtdn2ytaw" ];
                listen_addr = "0.0.0.0:${toString httpPort}";
                ssh_listen_addr = "0.0.0.0:${toString sshPort}";
                ssh_host_key_file = "${cfg.mounts.data.local}/ssh_host_ed25519";
              };
              repo.scan_path = "${cfg.mounts.data.local}/repos";
              acl.admission = "closed";
              secrets = {
                sealed_key_file = "${cfg.mounts.data.local}/sealed.bin";
                master_key_env = "KNOT_MASTER_KEY";
              };
              atproto.plc_directory = "https://plc.directory";
              lfs.store_path = "${cfg.mounts.data.local}/lfs";
              contact.email = "concept1928@gmail.com";
              xrpc = {
                trusted_proxy_header = "x-forwarded-for";
                trusted_proxies = [ "10.231.136.1" ];
              };
              messages.ssh = {
                greeting = [
                  "Hi {user}! You're authenticated to {knot} knot."
                  "This knot serves git over ssh, so there's no shell here. :P"
                  "Clone repo with: git clone git@{knot}:<repoDID>"
                ];
                greeting_unknown = [
                  "Hi there! This is the {knot} knot."
                  "This knot serves git over ssh, so there's no shell here. :P"
                  "Clone repo with: git clone git@{knot}:<repoDID>"
                  "Publish your ssh key on your atproto account so this knot can identify your pushes."
                ];
              };
            };
          };
        };
      };

      ensureDirs.dirs.${cfg.mounts.data.host} = {
        user = "root";
        group = "root";
      };

      custom.reverse-proxy.tangledKnot = {
        name = "Tangled Knot";
        url = cfg.hostname;
        port = httpPort;
        domain = "tangled.cncptpr.xyz";
        authentication = false;
      };
    };
}
