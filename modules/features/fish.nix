{ self, ... }:
{
  flake.nixosModules.fish =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    let
      system = pkgs.stdenv.hostPlatform.system;
      herdr = lib.getExe pkgs.herdr;
      tmux = lib.getExe self.packages.${system}.tmux;
      jq = lib.getExe pkgs.jq;
      yazi = lib.getExe self.packages.${system}.yazi;
    in
    {
      environment.systemPackages = with pkgs; [ devenv ];

      programs.zoxide = {
        enable = true;
        enableFishIntegration = true;
        enableBashIntegration = true;
        enableXonshIntegration = true;
      };

      programs.xonsh.enable = true;

      programs.fish = {
        enable = true;
        shellInit = ''
          function tmux-go
              set -l target (realpath $argv[1])
              set -l sess (basename $target)

              if set -q TMUX
                  ${tmux} switch-client -t $sess
                  if test $status -ne 0
                      ${tmux} new-session -d -s $sess -c $target
                      ${tmux} switch-client -t $sess
                  end
              else
                  ${tmux} new-session -A -s $sess -c $target
              end
          end

          function fish_greeting
          end

          function herdr-go
              set -l target (realpath $argv[1])
              set -l ws_id (${herdr} pane list | ${jq} -r --arg cwd "$target" '.result.panes[] | select(.cwd == $cwd) | .workspace_id' | head -1)

              if test -n "$ws_id" -a "$ws_id" != null
                  ${herdr} workspace focus $ws_id
              else
                  ${herdr} workspace create --cwd $target --focus
              end

              if not set -q HERDR_ENV
                  ${herdr}
              end
          end

          function yazi_picker
              set tmp_cwd (mktemp -t "yazi-cwd.XXXXXX")
              set tmp_chooser (mktemp -t "yazi-chooser.XXXXXX")
              command ${yazi} $argv --chooser-file="$tmp_chooser" --cwd-file="$tmp_cwd"
              if read -z chosen <"$tmp_chooser"; and test -d "$chosen"
                  printf "%s" "$chosen"
              else if read -z cwd <"$tmp_cwd"; and test -d "$cwd"
                  printf "%s" "$cwd"
              end
              command rm -f -- "$tmp_cwd" "$tmp_chooser"
          end

          function y
              set picked $(yazi_picker)
              if [ "$picked" != "$PWD" ];
                  builtin cd -- "$picked"
              end
          end

          function ty
              tmux-go $(yazi_picker)
          end

          function hy
              set picked $(yazi_picker)
              if test -d "$picked"
                  herdr-go "$picked"
              end
          end

          devenv hook fish | source

          function ns
            nix shell (string replace -r "" "nixpkgs#" ''$argv)
          end
        '';
        shellAliases = lib.mkMerge [
          {
            h0top = "ssh h0t2 -t btop";
            ls = lib.getExe pkgs.eza;
            ping-test = "sping 1.1.1.1 google.com cncptpr.xyz h0t2 papercut.othr.de git.fsim-ev.de";
            gs = "git status";
            ga = "git add -A";
            gap = "git add -p";
            gai = "git add -A --intent-to-add";
            gc = "git commit";
            gcm = "git commit -m";
            gp = "git push";
            gpf = "git push --force-with-lease";
            gl = "git pull";
            glr = "git pull -r";
            gd = "git diff";
            adog = "git log --all --decorate --oneline --graph";
            lg = "lazygit";
            grc = "git rebase --continue";
            gra = "git rebase --abort";
            gcd = "git switch";
            gmk = "git switch -c";
          }
          (lib.mkIf config.virtualisation.docker.enable {
            du = "sudo docker compose up -d";
            dua = "sudo docker compose up";
            dd = "sudo docker compose down";
            dr = "dd && du";
            dy = "sudo docker compose pull && dr";
          })
        ];
      };
    };
}
