-- GitHub Repository: https://github.com/folke/which-key.nvim
-- Description: Key map hints while you type
local wk = require('which-key')

wk.setup({})

wk.add({
  { '<leader>c', group = 'Code' },
  { '<leader>d', group = 'Diffview' },
  { '<leader>f', group = 'Find' },
  { '<leader>g', group = 'Git' },
  { '<leader>m', group = 'Harpoon' },
  { '<leader>s', group = 'Split' },
  { '<leader>t', group = 'Test/Debug' },
  { '<leader>x', group = 'Trouble' },
  { 'gr', group = 'LSP' },
  { 'ys', group = 'Surround add' },
  { 'ds', group = 'Surround delete' },
  { 'cs', group = 'Surround change' },
})
