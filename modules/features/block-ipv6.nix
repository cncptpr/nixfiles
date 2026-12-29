{
  flake.nixosModules.blockIPv6 = {
    networking.nftables.enable = true;
    networking.nftables.tables.ipv6-guard = {
      family = "ip6";
      content = ''
        chain input {
          type filter hook input priority 0;
          policy drop;
        }
      '';
    };
  };
}
