-- GitHub Repository: https://github.com/folke/lazydev.nvim
-- Description: Neovim API types and plugin modules for lua_ls, loaded as you
-- require them (completion source wired up in blink-cmp.lua)
require('lazydev').setup({
  library = {
    -- vim.uv types when `vim.uv` appears in a file
    { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
  },
})
