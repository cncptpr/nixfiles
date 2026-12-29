{ ... }:
{
  flake.nixosModules.git =
    { ... }:
    {
      programs.git = {
        enable = true;
        config = {
          user.email = "concept1928@gmail.com";
          user.name = "cncptpr";
          push.autoSetupRemote = true;
          alias.adog = "log --all --decorate --oneline --graph";
        };
      };

      programs.ssh.extraConfig = ''
        Host git.fsim-ev.de
          Port 8080

        Host tangled.cncptpr.xyz
          HostName tangled-knot
          User git
          Port 2222
          ProxyJump h0t2
      '';
    };
}
