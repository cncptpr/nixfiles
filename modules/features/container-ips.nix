{ ... }: {
  flake.nixosModules.containerIps =
    { lib, ... }:
    let
      ip = idx: "10.231.136.${toString idx}";
    in
    {
      options."custom"."containerIps" = lib.mkOption {
        type = lib.types.attrsOf lib.types.str;
      };
      config = {
        # This file defines stable ips for all containers.
        # Preferably this should be solved with mdns, like Docker does.
        custom.containerIps = {
          host = ip 1;
          memos = ip 2;
          pds = ip 3;
          jellyfin = ip 4;
        };
      };
    };
}
