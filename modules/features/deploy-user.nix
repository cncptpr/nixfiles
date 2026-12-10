{ ... }: {
  flake.nixosModules.deployUser = { lib, config, ... }: {

    users.users.deploy = {
      isNormalUser = true;
      description = "System deploy user";
      uid = 2000;
      extraGroups = [
        "wheel"
        "sudo"
      ];
      openssh.authorizedKeys.keys =
        let
          mkIfNotHost = hostname: value: lib.mkIf (config.networking.hostName != hostname) value;
        in
        [
          (mkIfNotHost "l4pt2" "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIORD/6qz7wZxaZZwF37bNQad4KZYVEzeeCOsorCRfpNs")
          (mkIfNotHost "d3t2" "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIAemPZp+ExfvOvH4V3b+YY2St2ov0+DtsKZ48YsAZnkZ")
          (mkIfNotHost "h0t2" "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIEnYWVgKbHfCAj+f/pN3cWPdYUZwWv+t70jBkNTQfnMw h0t2")
        ];
    };

    # Enable 'sudo' with SSH key
    security.pam = {
      services.sudo.sshAgentAuth = true;
      sshAgentAuth.enable = true;
    };

    nix.settings.trusted-users = [ "deploy" ];

  };
}
