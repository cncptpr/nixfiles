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
      version = "0.1.0-beta.1";
      appimage =
        if system == "x86_64-linux" then
          {
            file = "flectar-mail-${version}-linux-x64.AppImage";
            hash = "sha256-SCx+sa8u2YYX3Nbhkm/qkdrypp/6XhaeZLCkWQegH48=";
          }
        else if system == "aarch64-linux" then
          {
            file = "flectar-mail-${version}-linux-arm64.AppImage";
            hash = "sha256-iuWOjN2tu3HQUh2dCJZeTBOeyAuDEs4Sb7uY9i0cSdc=";
          }
        else
          throw "flectar-mail is only packaged for Linux x86_64 and aarch64";
      src = pkgs.fetchurl {
        url = "https://github.com/flectar/mail/releases/download/v${version}/${appimage.file}";
        inherit (appimage) hash;
      };
      contents = pkgs.appimageTools.extract {
        pname = "flectar-mail";
        inherit version src;
      };
      app = pkgs.appimageTools.wrapType2 {
        pname = "flectar-mail";
        inherit version src;
      };
      desktop = pkgs.runCommand "flectar-mail-desktop-${version}" { } ''
        install -Dm644 ${contents}/usr/share/applications/com.flectar.mail.desktop \
          $out/share/applications/com.flectar.mail.desktop
        install -Dm644 ${contents}/flectar-mail.png \
          $out/share/pixmaps/com.flectar.mail.png
      '';
    in
    pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      packages.flectar-mail = pkgs.symlinkJoin {
        name = "flectar-mail-${version}";
        paths = [
          app
          desktop
        ];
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
