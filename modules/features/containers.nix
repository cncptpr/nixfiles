{ self, ... }: {
  flake.nixosModules.containers = { lib, config, ... }: {
    imports = [ self.nixosModules.containerIps ];

    options."custom"."containers" = lib.mkOption {
      type = lib.types.attrsOf (
        lib.types.submodule (
          { name, ... }: {
            options = {
              "hostAddress" = lib.mkOption {
                type = lib.types.str;
                default = config.custom.containerIps.host;
              };
              "localAddress" = lib.mkOption {
                type = lib.types.str;
                default = config.custom.containerIps.${name};
              };
              "allowPorts" = lib.mkOption {
                type = lib.types.listOf lib.types.port;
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
        useOr = nullable: fallback: if nullable != null then nullable else fallback;
      in
      {
        networking.nat = {
          enable = true;
          internalInterfaces = [ "ve-*" ];
          externalInterface = "ens3";
          enableIPv6 = false;
        };

        containers = lib.mapAttrs (name: cfg: {
          autoStart = true;

          privateNetwork = true;
          hostAddress = useOr cfg.hostAddress config.custom.containerIps.host;
          localAddress = useOr cfg.localAddress config.custom.containerIps.${name};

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
              firewall.allowedTCPPorts = cfg.allowPorts;
              useHostResolvConf = lib.mkForce false;
            };

            services.resolved.enable = true;
            system.stateVersion = stateVersion;
          };
        }) config.custom.containers;
      };

  };
}
