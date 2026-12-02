-- GitHub Repository: https://github.com/ThePrimeagen/harpoon/tree/harpoon2
-- Description: Better marks
local harpoon = require('harpoon')

harpoon.setup({})

vim.keymap.set(
  'n',
  '<leader>ml',
  function() harpoon.ui:toggle_quick_menu(harpoon:list()) end,
  { desc = 'Harpoon list' }
)
vim.keymap.set('n', '<leader>ma', function() harpoon:list():add() end, { desc = 'Harpoon add' })

for i = 1, 5 do
  vim.keymap.set('n', '<leader>' .. i, function() harpoon:list():select(i) end, { desc = 'Harpoon ' .. i })
end
