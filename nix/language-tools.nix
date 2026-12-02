# Language servers and formatters the Lua config uses (nvim-lspconfig.lua,
# conform.lua), as a list. Also exported as lib.languageTools for anyone who
# wants the same tools on their shell's PATH.
pkgs:

with pkgs; [
  lua-language-server # Lua
  stylua # Lua
  nixd # Nix
  nixfmt # Nix
  ty # Python
  ruff # Python
  gopls # Go
  vtsls # TypeScript, JavaScript
  rust-analyzer # Rust (started by rustaceanvim)
]
