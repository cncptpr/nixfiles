{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/ca754bde9277dab4f3f654a09eea3d45e573f69d";
    nixpkgs-paperless.url = "github:NixOS/nixpkgs/nixos-26.11";
    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs-lib";
    };
    import-tree.url = "github:vic/import-tree";

    wrapper-modules = {
      url = "github:BirdeeHub/nix-wrapper-modules";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    devshell = {
      url = "github:numtide/devshell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-compat = {
      url = "github:edolstra/flake-compat";
      flake = false;
    };
    nixpkgs-lib.url = "github:nix-community/nixpkgs.lib";
    pre-commit-hooks = {
      url = "github:cachix/pre-commit-hooks.nix";
      inputs.flake-compat.follows = "flake-compat";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };
    flake-utils-plus = {
      url = "github:gytis-ivaskevicius/flake-utils-plus/v1.4.0";
      inputs.flake-utils.follows = "flake-utils";
    };
    haumea = {
      url = "github:nix-community/haumea/v0.2.2";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    systems.url = "github:nix-systems/default";
    nix-gleam = {
      url = "github:cncptpr/nix-gleam/fix/local-packages";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-yazi-plugins = {
      url = "github:cncptpr/nix-yazi-plugins";
      inputs.flake-utils.follows = "flake-utils";
      inputs.flake-utils-plus.follows = "flake-utils-plus";
      inputs.haumea.follows = "haumea";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-wrapper-modules.follows = "wrapper-modules";
      inputs.home-manager.follows = "home-manager";
      inputs.systems.follows = "systems";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.devshell.follows = "devshell";
      inputs.flake-compat.follows = "flake-compat";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.pre-commit-hooks.follows = "pre-commit-hooks";
      inputs.treefmt-nix.follows = "treefmt-nix";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.flake-compat.follows = "flake-compat";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.utils.follows = "flake-utils";
    };
    zen-browser = {
      url = "github:ar175-lol/zen-browser-flake-fix/fix/policies";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };

    perfect-smithing = {
      url = "github:cncptpr/perfect-smithing";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    shogging = {
      url = "github:cncptpr/shogging";
      inputs.nix-gleam.follows = "nix-gleam";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ensure-dirs = {
      url = "github:cncptpr/ensure-dirs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    tangled = {
      url = "git+https://tangled.org/tangled.org/core";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:AlvaroParker/helium-nix";
      inputs.flake-compat.follows = "flake-compat";
      inputs.flake-utils.follows = "flake-utils";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    leaf = {
      url = "github:RivoLink/leaf";
      flake = false;
    };
    sping = {
      url = "github:LambdaBytes/sping";
      flake = false;
    };
    nerdlog = {
      url = "github:dimonomid/nerdlog/v1.13.0";
      flake = false;
    };
    dealve-tui = {
      url = "github:kurama/dealve-tui";
      flake = false;
    };
    photocraft = {
      url = "github:nolight132/photocraft-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    flectar-mail = {
      url = "github:flectar/mail/v0.1.0-beta.1";
      flake = false;
    };
    signal-whisper = {
      # url = "git+file:///home/cncptpr/Projects/signal-whisper";
      url = "github:haennes/signal-whisper";
      # url = "github:cncptpr/signal-whisper/allow-all-voice-messages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mm = {
      # url = "git+file:///home/cncptpr/Projects/mm";
      url = "git+https://codeberg.org/cncptpr/mm";
      inputs.flake-parts.follows = "flake-parts";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url = "github:noctalia-dev/luciole/cachix";
      # inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      # inputs.nixpkgs.follows = "nixpkgs"; # this line is optional, prevents downloading two versions of nixpkgs but disables cache
    };
  };

  nixConfig = {
    extra-substituters = [ "https://noctalia.cachix.org" ];
    extra-trusted-public-keys = [
      "noctalia.cachix.org-1:pCOR47nnMEo5thcxNDtzWpOxNFQsBRglJzxWPp3dkU4="
    ];
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake {
      inputs = inputs;
    } (inputs.import-tree ./modules);
}
