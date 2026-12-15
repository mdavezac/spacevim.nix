{
  description = "Big Neovim Energy";

  nixConfig = {
    extra-substituters = ["https://cache.numtide.com"];
    extra-trusted-public-keys = ["niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    niri.url = "github:sodiboo/niri-flake";
    niri.inputs.nixpkgs-stable.follows = "nixpkgs";
    stylix.url = "github:danth/stylix";
    stylix.inputs.nixpkgs.follows = "nixpkgs";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    herdr-nvim = {
      url = "github:ChmaraX/herdr-nvim/v1.1.0";
      flake = false;
    };
    herdr-nvim-nav = {
      url = "github:aimdevlee/herdr-nvim-nav";
      flake = false;
    };

    rio-themes.url = "github:mbadolato/iTerm2-Color-Schemes";
    rio-themes.flake = false;
    nuscripts.url = "github:nushell/nu_scripts";
    nuscripts.flake = false;

    lazy-nvim.url = "github:folke/lazy.nvim";
    lazy-nvim.flake = false;
    lazy-dist.url = "github:LazyVim/LazyVim";
    lazy-dist.flake = false;

    unison-lang = {
      url = "github:ceedubs/unison-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Use llm-agents' own locked nixpkgs for compatible toolchains and outputs
    # that match the Numtide binary cache.
    llm-agents.url = "github:numtide/llm-agents.nix";

    maki = {
      url = "github:tontinton/maki/v0.7.4";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    linear-cli = {
      url = "github:schpet/linear-cli/v4.0.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs @ {nixpkgs, ...}: let
    mkNixvimPkgs = system:
      import inputs.nixvim.inputs.nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    mk-overlays = system: _: [
      (_: _: {nuscripts = inputs.nuscripts;})
      (_: _: let
        llm-agent-pkgs = inputs.llm-agents.packages.${system};
      in {
        codex = llm-agent-pkgs.codex;
        codex-acp = llm-agent-pkgs.codex-acp;
        pi = llm-agent-pkgs.pi.override {useBun = false;};
      })
      (_: _: {maki = inputs.maki.packages.${system}.default;})
      (_: _: {linear = inputs.linear-cli.packages.${system}.linear;})
      (import ./packages/pi-agent-rust.nix)
      (import ./packages/pyrefly.nix)
      (import ./packages/flowmark.nix)
      (import ./packages/semble.nix)
      (import ./packages/mdr.nix)
      (import ./packages/mdx.nix)
      (import ./packages/tsk.nix)
      (import ./packages/projections.nix)
    ];
  in {
    nixosConfigurations.loubakgou = let
      system = "x86_64-linux";
      nixvimPkgs = mkNixvimPkgs system;
      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          allowUnfreePredicate = _: true;
        };
      };
    in
      nixpkgs.lib.nixosSystem {
        inherit system;
        modules = [
          # Import the previous configuration.nix we used,
          # so the old configuration file still takes effect
          inputs.home-manager.nixosModules.home-manager
          inputs.niri.nixosModules.niri
          ./system/configuration.nix
          {
            nix.extraOptions = ''
              trusted-users = root mdavezac
            '';
            programs.nix-ld.enable = true;
            # programs.nix-ld.libraries = [];
            nixpkgs.overlays = mk-overlays system nixpkgs;
            home-manager.useGlobalPkgs = false;
            home-manager.useUserPackages = true;

            # TODO replace ryan with your own username
            home-manager.users.mdavezac = {
              imports = [
                inputs.nixvim.homeModules.nixvim
                inputs.stylix.homeModules.stylix
                ./home
                {
                  home.packages = [
                    pkgs.google-chrome
                    pkgs.dwarf-fortress-packages.dwarf-fortress-full
                  ];
                  stylix.targets.ghostty.enable = true;
                }
              ];
            };

            home-manager.backupFileExtension = "hm-backup";
            home-manager.extraSpecialArgs = {
              rio-themes = inputs.rio-themes;
              herdrNvim = inputs.herdr-nvim;
              herdrNvimNav = inputs.herdr-nvim-nav;
              overlays = mk-overlays system nixpkgs;
              inherit nixvimPkgs;
            };
          }
        ];
      };
    homeConfigurations = let
      system = "aarch64-darwin";
      nixvimPkgs = mkNixvimPkgs system;
      pkgs = import nixpkgs {
        inherit system;
        overlays = mk-overlays system nixpkgs;
        config = {
          allowUnfree = true;
          allowUnfreePredicate = _: true;
        };
      };
      modules = [
        inputs.nixvim.homeModules.nixvim
        inputs.stylix.homeModules.stylix
        {
          home.stateVersion = "24.11";
          programs.home-manager.enable = true;
          stylix.targets.gnome.enable = false;
          stylix.targets.gtk.enable = false;
          stylix.targets.kde.enable = false;
          stylix.targets.xfce.enable = false;
          imports = [
            # {services.gpg-agent.pinentry.package = s.defaultpkgs.pinentry-curses;}
            ./home/shell
            ./home/helix.nix
            ./home/nixvim
            ./home/stylix.nix
            ./home/ipython.nix
          ];
          home.packages = [pkgs.tsk pkgs.mdr pkgs.mdx pkgs.btop pkgs.projections pkgs.linear];
        }
      ];
      configuration = name:
        inputs.home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            herdrNvim = inputs.herdr-nvim;
            herdrNvimNav = inputs.herdr-nvim-nav;
            overlays = mk-overlays system nixpkgs;
            inherit nixvimPkgs;
          };
          modules =
            modules
            ++ [
              {
                home.username = name;
                home.homeDirectory = "/Users/${name}";
              }
            ];
        };
    in {
      mac = configuration "mac";
    };
  };
}
