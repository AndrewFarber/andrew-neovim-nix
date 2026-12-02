# Standalone Neovim with the config built in, for `nix run` without Home
# Manager. It loads its own init.lua, not ~/.config/nvim.
{
  lib,
  pkgs,
  settings ? { },
}:

let
  neovim = import ./nix/neovim.nix { inherit lib pkgs settings; };
in
pkgs.wrapNeovimUnstable pkgs.neovim-unwrapped {
  inherit (neovim) plugins;
  luaRcContent = neovim.initLua;
  withRuby = false;
  withPython3 = false;
  wrapperArgs = [
    "--suffix"
    "PATH"
    ":"
    (lib.makeBinPath neovim.extraPackages)
  ];
}
