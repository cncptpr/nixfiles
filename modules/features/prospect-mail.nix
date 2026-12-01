{ self, inputs, ... }:
{
  flake.nixosModules.prospectMail = { pkgs, ... }: {
    environment.systemPackages = [
      self.packages.${pkgs.stdenv.hostPlatform.system}.prospect-mail
    ];
  };

  perSystem =
    { system, ... }:
    let
      pkgs = inputs.nixpkgs.legacyPackages.${system};
      version = "1.3.2";
      appimage =
        if system == "x86_64-linux" then
          {
            file = "Prospect-Mail-${version}.AppImage";
            hash = "sha256-mCt9G7qNifjEsCiu17Upl2dotvSAkdbowtz0XIxH0GQ=";
          }
        else if system == "aarch64-linux" then
          {
            file = "Prospect-Mail-${version}-arm64.AppImage";
            hash = "sha256-veLMYYsLHLyVZnrukWFpIJqYBb9o0FUITltdDM13nDo=";
          }
        else
          throw "prospect-mail is only packaged for Linux x86_64 and aarch64";
      src = pkgs.fetchurl {
        url = "https://github.com/julian-alarcon/prospect-mail/releases/download/v${version}/${appimage.file}";
        inherit (appimage) hash;
      };
      contents = pkgs.appimageTools.extract {
        pname = "prospect-mail";
        inherit version src;
      };
      app = pkgs.appimageTools.wrapType2 {
        pname = "prospect-mail";
        inherit version src;
      };
      desktop = pkgs.runCommand "prospect-mail-desktop-${version}" { } ''
        install -Dm644 ${contents}/prospect-mail.desktop $out/share/applications/prospect-mail.desktop
        substituteInPlace $out/share/applications/prospect-mail.desktop \
          --replace-fail 'Exec=AppRun' 'Exec=prospect-mail'
        mkdir -p $out/share/icons
        cp -r ${contents}/usr/share/icons/hicolor $out/share/icons/
      '';
    in
    pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      packages.prospect-mail = pkgs.symlinkJoin {
        name = "prospect-mail-${version}";
        paths = [
          app
          desktop
        ];
        meta = with pkgs.lib; {
          description = "Unofficial desktop mail client for Microsoft Outlook";
          homepage = "https://github.com/julian-alarcon/prospect-mail";
          license = licenses.mit;
          mainProgram = "prospect-mail";
          platforms = [
            "x86_64-linux"
            "aarch64-linux"
          ];
        };
      };
    };
}
