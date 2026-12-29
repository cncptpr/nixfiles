{ self, ... }: {
  flake.nixosModules.dev = { pkgs, ... }: {

    imports = with self.nixosModules; [
      sping
      leaf
    ];

    environment.systemPackages = with pkgs; [
      tealdeer # tldr, but fast
      opencode
      fzf
      # devenv

      # Git
      lazygit
      gitoxide
      gh
      forgejo-cli # fj
      tangled-cli # tangled

      # Typst
      tinymist

      # Gleam
      gleam

      # Rust
      cargo
      cargo-leptos
      rust-analyzer
      rustc
      clippy
      bacon
      rustfmt

      # Python
      python3
      uv
      ty
      ruff

      # JS
      nodejs
      pnpm

      # C/C++
      libclang
      clang-tools
      gcc
      gnumake
      cmake
      meson
      ninja
      stdenv.cc.cc.lib
      zlib
      libcxx
      gdb
      gf
    ];

    programs.direnv = {
      enable = true;
      enableFishIntegration = true;
    };
  };
}
