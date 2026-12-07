{ self, inputs, ... }:
{
  flake.nixosModules.flectarMail = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.flectar-mail
    ];
  };

  perSystem =
    { system, ... }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
    in
    pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      packages.flectar-mail = pkgs.rustPlatform.buildRustPackage {
        pname = "flectar-mail";
        version = "0.1.0-beta.1";

        src = inputs.flectar-mail;
        cargoLock = {
          lockFile = "${inputs.flectar-mail}/Cargo.lock";
          outputHashes."flectar-mail-sync-client-0.1.0" =
            "sha256-3hNbAlNGnNP1d1CJi1iCLujRXEKyB/Jlk8IvYZGxi5g=";
        };
        cargoBuildFlags = [
          "--bin"
          "flectar-mail"
        ];
        nativeBuildInputs = [
          pkgs.pkg-config
          pkgs.python3
        ];
        buildInputs = with pkgs; [
          aws-lc
          dbus
          fontconfig
          libx11
          libxcb
          libxcursor
          libxkbcommon
          vulkan-loader
          wayland
        ];
        doCheck = false;

        meta = with pkgs.lib; {
          description = "Native open-source email client";
          homepage = "https://github.com/flectar/mail";
          license = licenses.agpl3Only;
          mainProgram = "flectar-mail";
          platforms = [
            "x86_64-linux"
            "aarch64-linux"
          ];
        };
      };
    };
}
