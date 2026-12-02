# Home Manager module. It configures programs.neovim, whose plugin and package
# lists merge with other modules', so a system config can add plugins (for
# example colorschemes for colorschemeFile to pick from) next to this one.
{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.programs.andrew-neovim;

  neovim = import ./nix/neovim.nix {
    inherit lib pkgs;
    settings = {
      inherit (cfg) colorscheme;
      colorscheme_file = cfg.colorschemeFile;
      nixd = {
        inherit (cfg.nixd) flake;
        nixos_configuration = cfg.nixd.nixosConfiguration;
      };
    };
  };
in
{
  options.programs.andrew-neovim = {
    enable = lib.mkEnableOption "Andrew's Neovim configuration";

    defaultEditor = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Make Neovim the default editor (EDITOR).";
    };

    colorscheme = lib.mkOption {
      type = lib.types.str;
      default = "habamax";
      description = ''
        Colorscheme to use when colorschemeFile is unset or missing. Install
        its plugin with extraPlugins unless it ships with Neovim.
      '';
    };

    colorschemeFile = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "~/.config/andrewos/neovim-theme.lua";
      description = ''
        Lua file run at startup to set the colorscheme. It is a path, not a
        store file, and is read on every start, so whatever writes it can
        switch themes without rebuilding Neovim. `~` is expanded.
      '';
    };

    nixd = {
      flake = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "~/nixos-config";
        description = ''
          Flake nixd reads NixOS and Home Manager options from, for option
          completion. Null leaves option completion off.
        '';
      };

      nixosConfiguration = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        description = ''
          nixosConfigurations attribute to read options from. Null uses the
          machine's hostname at startup.
        '';
      };
    };

    extraPlugins = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Additional Vim plugins.";
    };

    extraPackages = lib.mkOption {
      type = lib.types.listOf lib.types.package;
      default = [ ];
      description = "Additional programs on Neovim's PATH.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.neovim = {
      enable = true;
      inherit (cfg) defaultEditor;
      # Defaults, so another module can still turn the providers on
      withRuby = lib.mkDefault false;
      withPython3 = lib.mkDefault false;
      inherit (neovim) initLua;
      plugins = neovim.plugins ++ cfg.extraPlugins;
      extraPackages = neovim.extraPackages ++ cfg.extraPackages;
    };
  };
}
