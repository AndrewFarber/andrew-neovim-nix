-- GitHub Repository: https://github.com/neovim/nvim-lspconfig
-- Description: "Data only" repository providing basic Neovim LSP defaults
-- (lsp/<name>.lua), configured with vim.lsp.config and started with
-- vim.lsp.enable. blink.cmp registers its completion capabilities for every
-- server itself (vim.lsp.config('*')).

-- Diagnostics: Neovim 0.11+ shows only signs by default
vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
})

-- Python: ty (Astral) for types and navigation, ruff for linting, fixes and
-- import sorting. Both use nvim-lspconfig's defaults (lsp/ty.lua, lsp/ruff.lua).

-- nixd: NixOS / Home Manager option completion needs a flake to read the
-- options from, set through the Nix module (programs.andrew-neovim.nixd)
local nixd_cfg = (vim.g.andrew_neovim or {}).nixd or {}
local nixd_settings = { formatting = { command = { 'nixfmt' } } }

-- A Nix string literal for `s`: escapes \, " and $ (so ${ can't interpolate)
local function nix_string(s) return '"' .. s:gsub('[\\"$]', '\\%0') .. '"' end

if nixd_cfg.flake then
  local flake = vim.fn.expand(nixd_cfg.flake)
  local host = nixd_cfg.nixos_configuration or vim.fn.hostname()
  -- The attribute is quoted: hostnames like foo.local would otherwise read
  -- as a nested attribute path
  local nixos_opts = ('(builtins.getFlake %s).nixosConfigurations.%s.options'):format(
    nix_string(flake),
    nix_string(host)
  )
  nixd_settings.options = {
    nixos = { expr = nixos_opts },
    home_manager = { expr = nixos_opts .. '.home-manager.users.type.getSubOptions []' },
  }
end

vim.lsp.config('nixd', {
  settings = { nixd = nixd_settings },
})

-- lua_ls: the Neovim API types come from lazydev (plugins/lazydev.lua)

-- Rust: rustaceanvim starts rust-analyzer itself (don't enable it here)
vim.lsp.enable({ 'ty', 'ruff', 'gopls', 'vtsls', 'nixd', 'lua_ls' })

-- Keymaps: Neovim's defaults stay (grn rename, gra code action, grx codelens,
-- K hover, <C-s> signature help); the lists open in Telescope instead.
vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('lsp-attach', { clear = true }),

  callback = function(event)
    local telescope = require('telescope.builtin')
    local client = vim.lsp.get_client_by_id(event.data.client_id)

    local map = function(keys, func, desc) vim.keymap.set('n', keys, func, { buffer = event.buf, desc = desc }) end

    map('gd', telescope.lsp_definitions, 'Goto Definition')
    map('grr', telescope.lsp_references, 'Goto References')
    map('gri', telescope.lsp_implementations, 'Goto Implementation')
    map('grt', telescope.lsp_type_definitions, 'Goto Type Definition')
    map('<leader>fs', telescope.lsp_document_symbols, 'Find Symbols (file)')
    map('<leader>fS', telescope.lsp_dynamic_workspace_symbols, 'Find Symbols (workspace)')
    map('<leader>ci', telescope.lsp_incoming_calls, 'Incoming Calls (callers)')
    map('<leader>co', telescope.lsp_outgoing_calls, 'Outgoing Calls (callees)')

    -- ty answers hover; ruff's would duplicate it
    if client and client.name == 'ruff' then client.server_capabilities.hoverProvider = false end

    -- Highlight the symbol under the cursor and its references
    if client and client:supports_method('textDocument/documentHighlight', event.buf) then
      local group = vim.api.nvim_create_augroup('lsp-highlight', { clear = false })
      vim.api.nvim_clear_autocmds({ group = group, buffer = event.buf })

      vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.document_highlight,
      })

      vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
        buffer = event.buf,
        group = group,
        callback = vim.lsp.buf.clear_references,
      })

      vim.api.nvim_create_autocmd('LspDetach', {
        buffer = event.buf,
        group = group,
        callback = function(event2)
          -- Fires for every client that leaves; keep highlighting while
          -- another attached client still supports it
          for _, other in ipairs(vim.lsp.get_clients({ bufnr = event2.buf })) do
            if
              other.id ~= event2.data.client_id
              and other:supports_method('textDocument/documentHighlight', event2.buf)
            then
              return
            end
          end
          vim.lsp.buf.clear_references()
          vim.api.nvim_clear_autocmds({ group = group, buffer = event2.buf })
        end,
      })
    end
  end,
})
