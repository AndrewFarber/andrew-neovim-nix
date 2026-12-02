# andrew-neovim-nix

[![test](https://github.com/AndrewFarber/andrew-neovim-nix/actions/workflows/test.yml/badge.svg)](https://github.com/AndrewFarber/andrew-neovim-nix/actions/workflows/test.yml)

My Neovim configuration, with every plugin, treesitter parser, language
server and formatter supplied by Nix. No plugin manager, nothing downloaded
at runtime.

It is self-contained: every program it runs (git, ripgrep, fd, the language
servers, formatters and debuggers, a clipboard tool) is on Neovim's own PATH,
so it doesn't depend on what else is installed. They are appended to PATH,
so a project's own version, from a dev shell for example, still wins.

Includes blink.cmp completion, conform formatting, Telescope, Treesitter
textobjects, neotest, nvim-dap, lazydev, gitsigns, diffview, oil,
harpoon, flash, trouble, noice, which-key, lualine, nvim-surround,
nvim-autopairs and vim-sleuth. vim-sleuth detects each file's indentation;
2 spaces is only the fallback. The shortcuts are in
[docs/keybindings.md](docs/keybindings.md).

## Languages

| Language | Language server | Tests (neotest) | Debugger | Formatter |
|---|---|---|---|---|
| Python | ty, ruff | neotest-python (pytest) | debugpy | ruff |
| Go | gopls | neotest-golang | delve (nvim-dap-go) | gopls |
| TypeScript / JavaScript | vtsls | neotest-vitest, neotest-jest | js-debug | the project's prettier, else vtsls |
| Rust | rust-analyzer (rustaceanvim) | rustaceanvim | codelldb | rust-analyzer (rustfmt) |
| Lua | lua_ls, lazydev | | | stylua |
| Nix | nixd | | | nixfmt |

The toolchain is the project's: Python with pytest, Go, the project's
`node_modules` (with vitest or jest), and cargo. A TypeScript project needs a
`tsconfig.json` for references across files. Go tests run without `-race`,
which needs a C compiler. codelldb is only installed on systems where nixpkgs
builds it; elsewhere Rust tests run but can't be debugged.

`<leader>ft` lists the tests for the symbol under the cursor, in any of
these languages: every test that references it, directly or through up to
three levels of helpers. `<CR>` debugs the selected test.

Supports `x86_64-linux`, `aarch64-linux` and `aarch64-darwin`.

## Try it

```sh
nix run github:AndrewFarber/andrew-neovim-nix
```

The packaged Neovim loads its own config, not `~/.config/nvim`, so trying it
doesn't touch an existing setup. Its colorscheme is Neovim's built-in
`habamax`.

## Use with Home Manager

```nix
inputs.andrew-neovim.url = "github:AndrewFarber/andrew-neovim-nix";

# in the Home Manager configuration
imports = [ inputs.andrew-neovim.homeManagerModules.default ];
programs.andrew-neovim.enable = true;
```

The module configures Home Manager's `programs.neovim` with plugins from your
own nixpkgs. It writes `~/.config/nvim/init.lua`, so it replaces an existing
`init.lua`. Other modules can still add to `programs.neovim.plugins` and
`programs.neovim.extraPackages`.

| Option | Default | Description |
|---|---|---|
| `enable` | `false` | Install Neovim with this configuration |
| `defaultEditor` | `true` | Set `EDITOR` to Neovim |
| `colorscheme` | `"habamax"` | Colorscheme used when `colorschemeFile` is unset or missing |
| `colorschemeFile` | `null` | Lua file run at startup to set the colorscheme (see below) |
| `nixd.flake` | `null` | Flake nixd reads NixOS and Home Manager options from |
| `nixd.nixosConfiguration` | `null` | `nixosConfigurations` entry to use; `null` uses the hostname |
| `extraPlugins` | `[ ]` | More Vim plugins |
| `extraPackages` | `[ ]` | More programs on Neovim's PATH |

### Colorschemes

For a fixed colorscheme, install its plugin and name it:

```nix
programs.andrew-neovim = {
  colorscheme = "tokyonight";
  extraPlugins = [ pkgs.vimPlugins.tokyonight-nvim ];
};
```

`colorschemeFile` is for a system that switches themes without rebuilding.
It is a plain path (`~` is expanded), not a store file, and it is read on
every start, so whatever writes the file controls the theme. Install every
colorscheme the file might pick, and fall back to `colorscheme` if the file is
missing or fails:

```nix
programs.andrew-neovim.colorschemeFile = "~/.config/my-theme/neovim.lua";
programs.neovim.plugins = with pkgs.vimPlugins; [ gruvbox-nvim tokyonight-nvim ];
```

```lua
-- ~/.config/my-theme/neovim.lua
vim.cmd.colorscheme('gruvbox')
```

### Nix option completion

nixd completes NixOS and Home Manager options once it knows which flake to
read them from. Home Manager options are read from a NixOS configuration that
uses Home Manager as a NixOS module.

```nix
programs.andrew-neovim.nixd.flake = "~/nixos-config";
```

### Language tools

The language servers and formatters are on Neovim's own PATH. To have the
same tools in your shell:

```nix
home.packages = inputs.andrew-neovim.lib.languageTools pkgs;
```

## Development

Tools come from the dev shell (`nix develop`, or `direnv allow`).

```sh
just lint                  # nixfmt, statix, deadnix, stylua, actionlint
just fmt                   # format Nix and Lua files
just test                  # fast tests (also run by `nix flake check`)
just test-integration      # per-language integration tests (slower)
just test-integration go   # one language: python, go, typescript, rust
just run                   # launch the packaged Neovim
```

The Lua config lives in [config/lua/andrew/](config/lua/andrew/) and is
installed as a plugin, so its modules are namespaced (`require('andrew.…')`).
Settings from the Nix module reach it as `vim.g.andrew_neovim`.

## Tests

The tests in [tests/](tests/) run inside the packaged Neovim, with the full
config, under plenary's busted, in the Nix sandbox: no network, a fresh
home, and only the programs each test lists on PATH.

- `tests/spec/` (fast, part of `nix flake check`):
  - `startup_spec.lua`: Neovim starts without errors, every program it runs
    is on its own PATH, every language server it enables has its command,
    and each filetype opens without errors and with treesitter highlighting.
  - `keymaps_spec.lua`: the documented keys exist, Neovim keys the config
    leaves alone stay unmapped, and `]c` / `]a` fall back to Neovim's own.
  - `compat_spec.lua`: the code that relies on plugin internals or works
    around plugin bugs still works (and says when a workaround can go).
- `tests/integration/` (slower, `just test-integration`): for each language,
  in a fixture project under `tests/fixtures/`, the language server attaches,
  `<leader>ft` finds the tests for a function (directly and through
  helpers), `<leader>tc` runs exactly those, and debugging one stops at a
  breakpoint. The toolchains come from Nix; the TypeScript fixture's
  `node_modules` is built from its `package-lock.json`.

CI (`.github/workflows/test.yml`) runs lint, the fast tests (x86_64 and
aarch64 Linux) and the integration tests on every push and pull request,
and weekly. `update-lock.yml` bumps nixpkgs weekly and commits the new
`flake.lock` only if all the tests pass; Dependabot updates the pinned
actions and the TypeScript fixture's npm packages. To test a bump by hand:
`just update-lock && just test && just test-integration`.
