# What the Home Manager module and the standalone package share: the plugins,
# the programs on Neovim's PATH, and the init.lua that passes the settings to
# the Lua config.
{
  lib,
  pkgs,
  settings ? { },
}:

let
  # The Lua config, as a plugin: its lua/andrew/ goes on the runtimepath, so
  # nothing is linked into ~/.config/nvim.
  config = pkgs.vimUtils.buildVimPlugin {
    pname = "andrew-neovim-config";
    version = "0";
    src = ../config;
    # The modules require other plugins, which aren't present when the
    # plugin is built on its own; the flake's smoke check loads it instead.
    doCheck = false;
  };

  # Rust debugger; vscode-lldb doesn't build everywhere
  codelldb = pkgs.vscode-extensions.vadimcn.vscode-lldb.adapter;
  hasCodelldb = lib.meta.availableOn pkgs.stdenv.hostPlatform codelldb;
in
{
  plugins = with pkgs.vimPlugins; [
    config

    # Dependencies
    neotest
    nui-nvim
    nvim-notify # noice: notification view
    nvim-dap-go
    nvim-dap-python
    nvim-dap-ui
    nvim-web-devicons
    plenary-nvim
    telescope-fzf-native-nvim
    telescope-ui-select-nvim

    # Core
    blink-cmp
    conform-nvim
    diffview-nvim
    flash-nvim
    gitsigns-nvim
    harpoon2
    lazydev-nvim
    lualine-nvim
    neotest-golang
    neotest-jest
    neotest-python
    neotest-vitest
    noice-nvim
    nvim-autopairs
    nvim-dap
    nvim-lspconfig
    nvim-surround
    nvim-treesitter-textobjects
    (nvim-treesitter.withPlugins (p: [
      p.bash
      p.go
      p.gomod
      p.gosum
      p.gowork
      p.javascript
      p.json
      p.lua
      p.markdown
      p.nix
      p.python
      p.regex
      p.rust
      p.toml
      p.tsx
      p.typescript
      p.vimdoc
    ]))
    oil-nvim
    rustaceanvim # Rust: rust-analyzer, neotest adapter, debugging
    telescope-nvim
    trouble-nvim
    vim-sleuth
    which-key-nvim
  ];

  # Every program the config runs, on Neovim's own PATH, so it works whatever
  # the user has (or hasn't) installed. Appended to PATH: a project's own
  # version (from a dev shell, say) still wins.
  extraPackages = [
    pkgs.fd # telescope find_files
    pkgs.git # gitsigns, diffview
    pkgs.delve # nvim-dap-go (dlv)
    pkgs.python3Packages.debugpy # nvim-dap-python (debugpy-adapter)
    pkgs.ripgrep # telescope live_grep
    pkgs.vscode-js-debug # pwa-node adapter (js-debug)
  ]
  # rustaceanvim (codelldb), where it builds
  ++ lib.optional hasCodelldb codelldb
  # clipboard = unnamedplus; macOS has pbcopy built in
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    pkgs.wl-clipboard # Wayland
    pkgs.xclip # X11
  ]
  ++ import ./language-tools.nix pkgs;

  # What the flake's check expects to find on PATH (the executables above)
  executables = [
    "debugpy-adapter"
    "dlv"
    "fd"
    "git"
    "gopls"
    "js-debug"
    "lua-language-server"
    "nixd"
    "nixfmt"
    "rg"
    "ruff"
    "rust-analyzer"
    "stylua"
    "ty"
    "vtsls"
  ]
  ++ lib.optional hasCodelldb "codelldb"
  ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    "wl-copy"
    "xclip"
  ];

  initLua = ''
    vim.g.andrew_neovim = ${lib.generators.toLua { } settings}
    require('andrew')
  '';
}
