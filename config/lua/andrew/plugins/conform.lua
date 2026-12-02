-- GitHub Repository: https://github.com/stevearc/conform.nvim
-- Description: Lightweight formatter plugin for Neovim
require('conform').setup({
  formatters_by_ft = {
    lua = { 'stylua' },
    nix = { 'nixfmt' },
    python = { 'ruff_format' },
    -- The project's prettier (node_modules); else the language server
    javascript = { 'prettier' },
    javascriptreact = { 'prettier' },
    typescript = { 'prettier' },
    typescriptreact = { 'prettier' },
    -- Go and Rust: the language server (gopls: gofmt rules; rust-analyzer:
    -- the toolchain's rustfmt), through lsp_format = 'fallback' below
  },
})

vim.keymap.set(
  { 'n', 'x' },
  '<leader>cf',
  function() require('conform').format({ async = true, lsp_format = 'fallback' }) end,
  { desc = 'Format buffer' }
)
