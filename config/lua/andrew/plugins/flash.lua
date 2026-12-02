-- GitHub Repository: https://github.com/folke/flash.nvim
-- Description: Fast cursor navigation with search labels
local flash = require('flash')

flash.setup({
  modes = {
    char = {
      jump_labels = true,
    },
  },
})

vim.keymap.set({ 'n', 'x', 'o' }, 's', flash.jump, { desc = 'Flash' })
-- Not in visual mode: nvim-surround's S surrounds the selection there
vim.keymap.set({ 'n', 'o' }, 'S', flash.treesitter, { desc = 'Flash Treesitter' })
vim.keymap.set('c', '<c-s>', flash.toggle, { desc = 'Toggle Flash Search' })
