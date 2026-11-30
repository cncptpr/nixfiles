{ inputs, ... }: {
  flake.nixosModules.luciole = { pkgs, ... }: {
    environment.systemPackages = [ inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default ];
  };
}
