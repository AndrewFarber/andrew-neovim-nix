{
  description = "Andrew's Neovim configuration, managed by Nix";

  # Home Manager users get plugins from their own nixpkgs (the module uses the
  # pkgs it is evaluated with); `packages` uses this flake's locked nixpkgs.
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forAllSystems = f: nixpkgs.lib.genAttrs systems (system: f nixpkgs.legacyPackages.${system});
    in
    {
      homeManagerModules.default = ./module.nix;

      packages = forAllSystems (pkgs: {
        andrew-neovim = pkgs.callPackage ./package.nix { };
        default = self.packages.${pkgs.stdenv.hostPlatform.system}.andrew-neovim;
      });

      lib.languageTools = import ./nix/language-tools.nix;

      # The fast specs in tests/spec (startup, keymaps, compat), run by
      # `nix flake check`
      checks = forAllSystems (
        pkgs:
        {
          nvim = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
        }
        // self.legacyPackages.${pkgs.stdenv.hostPlatform.system}.tests.spec
      );

      # All tests, including the slower per-language integration tests in
      # tests/integration: `nix build .#tests.integration.go`
      legacyPackages = forAllSystems (pkgs: {
        tests = import ./nix/tests.nix {
          inherit (pkgs) lib;
          inherit pkgs;
          nvim = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          inherit
            (import ./nix/neovim.nix {
              inherit (pkgs) lib;
              inherit pkgs;
            })
            executables
            ;
        };
      });

      apps = forAllSystems (pkgs: {
        default = {
          type = "app";
          program = nixpkgs.lib.getExe self.packages.${pkgs.stdenv.hostPlatform.system}.default;
          meta.description = "Run Neovim with Andrew's configuration";
        };
      });

      devShells = forAllSystems (pkgs: {
        default = pkgs.mkShellNoCC {
          packages = with pkgs; [
            # lint
            actionlint
            deadnix
            nixfmt
            statix
            stylua
            # tasks
            just
          ];
        };
      });

      formatter = forAllSystems (pkgs: pkgs.nixfmt-tree);
    };
}
