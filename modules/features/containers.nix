{ ... }: {
  flake.nixosModules.containers = { lib, config, ... }: {
    options."custom"."containers" = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }: {
            options = {
              "hostname" = lib.mkOption {
                type = lib.types.str;
                default = name;
              };
              "allowTCPPorts" = lib.mkOption {
                type = lib.types.listOf lib.types.port;
                default = [ ];
              };
              "allowUDPPorts" = lib.mkOption {
                type = lib.types.listOf lib.types.port;
                default = [ ];
              };
              "allowedDevices" = lib.mkOption {
                type = lib.types.listOf (
                  lib.types.submodule {
                    options = {
                      node = lib.mkOption {
                        type = lib.types.str;
                      };
                      modifier = lib.mkOption {
                        type = lib.types.str;
                      };
                    };
                  }
                );
                default = [ ];
              };
              "mounts" = lib.mkOption {
                type = lib.types.attrsOf (
                  lib.types.submodule {
                    options = {
                      "host" = lib.mkOption {
                        type = lib.types.path;
                      };
                      "local" = lib.mkOption {
                        type = lib.types.path;
                      };
                      "isReadOnly" = lib.mkOption {
                        type = lib.types.bool;
                        default = false;
                      };
                    };
                  }
                );
              };
              "module" = lib.mkOption {
                type = lib.types.deferredModule;
              };
            };
          }
        )
      );
    };

    config =
      let
        stateVersion = config.system.stateVersion;
        bridgeName = "br-containers";
        bridgeAddress = "10.231.136.1";
      in
      {
        networking.nat = {
          enable = true;

          # Allow containers to reach the internet via the host.
          internalInterfaces = [ bridgeName ];
          externalInterface = "enp2s0";
          enableIPv6 = false;
        };

        # Shared bridge for all containers.
        networking.bridges.${bridgeName}.interfaces = [ ];
        networking.interfaces.${bridgeName}.ipv4.addresses = [
          {
            address = bridgeAddress;
            prefixLength = 24;
          }
        ];

        # Container -> Host firewall
        # - 53 TCP/UDP is DNS
        # - 67 UDP is DHCP
        # Does not restict Container <-> Container traffic.
        networking.firewall.interfaces.${bridgeName} = {
          allowedTCPPorts = [ 53 ];
          allowedUDPPorts = [
            53
            67
          ];
        };

        # Gives containers ips via DHCP
        # and exposes hostnames via DNS.
        services.dnsmasq = {
          enable = true;
          settings = {
            interface = [
              bridgeName
              "lo"
            ];
            listen-address = [
              bridgeAddress
              "127.0.0.1"
            ];
            bind-interfaces = true;
            dhcp-authoritative = true;
            dhcp-range = [ "10.231.136.100,10.231.136.250,255.255.255.0,12h" ];
            dhcp-option = [
              "option:router,${bridgeAddress}"
              "option:dns-server,${bridgeAddress}"
            ];
          };
        };

        containers = lib.mapAttrs (name: cfg: {
          autoStart = true;

          privateNetwork = true;
          hostBridge = bridgeName;
          allowedDevices = cfg.allowedDevices;

          bindMounts = lib.mergeAttrsList (
            lib.mapAttrsToList (_: mount: {
              ${mount.local} = {
                hostPath = mount.host;
                isReadOnly = mount.isReadOnly;
              };
            }) cfg.mounts
          );

          config = { lib, ... }: {
            imports = [ cfg.module ];
            networking = {
              hostName = cfg.hostname;
              useDHCP = lib.mkForce true;
              firewall.allowedTCPPorts = cfg.allowTCPPorts;
              firewall.allowedUDPPorts = cfg.allowUDPPorts;

              useHostResolvConf = lib.mkForce false;
            };

            services.resolved.enable = true;
            system.stateVersion = stateVersion;
          };
        }) config.custom.containers;
      };

  };
}
