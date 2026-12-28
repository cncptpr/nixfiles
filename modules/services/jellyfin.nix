{ ... }:
{
  flake.nixosModules.jellyfin =
    { config, ... }:
    let
      port = 8096;
      cfg = config.custom.containers.jellyfin;
      rp = config.custom.reverse-proxy.jellyfin;
    in
    {
      custom.containers.jellyfin = {
        allowedDevices = [
          {
            node = "/dev/dri/renderD128";
            modifier = "rw";
          }
        ];

        mounts = {
          config = {
            local = "/var/lib/jellyfin";
            host = "/mass/data/jellyfin/config";
          };
          cache = {
            local = "/var/cache/jellyfin";
            host = "/mass/noback/jellyfin/cache";
          };
          media = {
            local = "/media";
            host = "/mass/noback/servarr/jellyfin";
          };
          renderDevice = {
            local = "/dev/dri/renderD128";
            host = "/dev/dri/renderD128";
          };
        };

        module = { ... }: {
          services.jellyfin = {
            enable = true;
            dataDir = cfg.mounts.config.local;
            cacheDir = cfg.mounts.cache.local;
            openFirewall = true;
            hardwareAcceleration = {
              enable = true;
              device = "/dev/dri/renderD128";
            };
          };

          # users.groups.jellyfin-device.gid = 988;
          # users.users.jellyfin.extraGroups = [ "jellyfin-device" ];

          systemd.services.jellyfin.environment.JELLYFIN_PublishedServerUrl = "https://${rp.domain}";
        };
      };

      custom.reverse-proxy.jellyfin = {
        name = "Jellyfin";
        url = cfg.localAddress;
        port = port;
        domain = "jellyfin.cncptpr.xyz";
        authentication = false;
      };
    };
}
