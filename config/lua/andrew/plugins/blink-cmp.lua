-- GitHub Repository: https://github.com/saghen/blink.cmp
-- Description: Performant, batteries-included completion plugin
local blink = require('blink.cmp')

blink.setup({
  keymap = {
    preset = 'default',
    ['<C-j>'] = { 'select_next', 'fallback' },
    ['<C-k>'] = { 'select_prev', 'fallback' },
    ['<CR>'] = { 'accept', 'fallback' },
  },

  sources = {
    default = { 'lazydev', 'lsp', 'path', 'buffer' },
    providers = {
      -- require('...') module names and ---@module annotations in Lua
      lazydev = {
        name = 'LazyDev',
        module = 'lazydev.integrations.blink',
        score_offset = 100,
      },
    },
  },

  completion = {
    documentation = {
      auto_show = true,
    },
  },
})
