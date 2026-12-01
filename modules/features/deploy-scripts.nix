{ self, inputs, ... }:
{
  flake.nixosModules.deployScripts =
    { pkgs, ... }:
    let
      lib = inputs.nixpkgs.lib;
      deployNodes = self.deploy.nodes or { };
      git = lib.getExe pkgs.git;
      deploy = lib.getExe pkgs.deploy-rs;
      rom = lib.getExe pkgs.rom;
    in
    {
      environment.systemPackages = (
        deployNodes
        |> lib.mapAttrsToList (
          name: _:
          pkgs.writeShellScriptBin "deploy-${name}" ''
            set -euo pipefail
            ${git} add --intent-to-add -A
            ${deploy} -sk --targets ".#${name}" "$@" -- --log-format internal-json -v 2>&1 | ${rom}
          ''
        )
      );
    };
}
