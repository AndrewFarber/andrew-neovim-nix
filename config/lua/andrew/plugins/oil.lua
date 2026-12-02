-- GitHub Repository: https://github.com/stevearc/oil.nvim
-- Description: A file explorer that lets you edit your filesystem like a buffer
require('oil').setup({
  default_file_explorer = true,
  columns = {
    'icon',
  },
  use_default_keymaps = true,
  view_options = {
    show_hidden = true,
    is_always_hidden = function(name)
      local hidden = { '.git', '.venv', '.direnv', '.pytest_cache', '.ruff_cache', '.mypy_cache', '.dmypy.json' }
      for _, h in ipairs(hidden) do
        if name == h then return true end
      end
      return false
    end,
  },
})

vim.keymap.set('n', '<leader>e', '<CMD>Oil<CR>', { desc = 'File Explorer' })
