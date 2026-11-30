{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    import-tree.url = "github:vic/import-tree";

    wrapper-modules.url = "github:BirdeeHub/nix-wrapper-modules";

    nix-yazi-plugins = {
      url = "github:cncptpr/nix-yazi-plugins";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-wrapper-modules.follows = "wrapper-modules";
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    agenix-rekey = {
      url = "github:oddlama/agenix-rekey";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zen-browser = {
      url = "github:ar175-lol/zen-browser-flake-fix/fix/policies";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    perfect-smithing = {
      url = "github:cncptpr/perfect-smithing";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    shogging = {
      url = "github:cncptpr/shogging";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    ensure-dirs = {
      url = "github:cncptpr/ensure-dirs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    helium = {
      url = "github:AlvaroParker/helium-nix";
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
    signal-whisper = {
      # url = "git+file:///home/cncptpr/Projects/signal-whisper";
      url = "github:haennes/signal-whisper";
      # url = "github:cncptpr/signal-whisper/allow-all-voice-messages";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mm = {
      # url = "git+file:///home/cncptpr/Projects/mm";
      url = "git+https://codeberg.org/cncptpr/mm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    luciole = {
      url="github:noctalia-dev/luciole/cachix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs:
    inputs.flake-parts.lib.mkFlake {
      inputs = inputs;
    } (inputs.import-tree ./modules);
}
