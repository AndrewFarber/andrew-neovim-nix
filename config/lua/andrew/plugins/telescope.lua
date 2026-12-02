-- GitHub Repository: https://github.com/nvim-telescope/telescope.nvim
-- Description: Fuzzy finder
local open_with_trouble = require('trouble.sources.telescope').open

require('telescope').setup({
  extensions = {
    ['ui-select'] = {
      require('telescope.themes').get_dropdown(),
    },
  },
  defaults = {
    -- foo.py  app/services: the name stays readable in deep trees
    path_display = { 'filename_first' },
    mappings = {
      i = {
        ['<C-k>'] = {
          require('telescope.actions').move_selection_previous,
          type = 'action',
          opts = { silent = true, nowait = true },
        },
        ['<C-j>'] = {
          require('telescope.actions').move_selection_next,
          type = 'action',
          opts = { silent = true, nowait = true },
        },
        -- Send the results (or the selected ones) to a Trouble list
        ['<C-t>'] = open_with_trouble,
      },
      n = {
        ['<C-t>'] = open_with_trouble,
      },
    },
  },
})

pcall(require('telescope').load_extension, 'fzf')
pcall(require('telescope').load_extension, 'ui-select')
local builtin = require('telescope.builtin')
local km = vim.keymap

km.set('n', '<leader>ff', builtin.find_files, { desc = 'Find Files' })
km.set('n', '<leader>fg', builtin.live_grep, { desc = 'Find Grep' })
km.set({ 'n', 'x' }, '<leader>fw', builtin.grep_string, { desc = 'Find Word (or selection)' })
km.set('n', '<leader>fR', builtin.resume, { desc = 'Resume last picker' })
km.set(
  'n',
  '<leader>ft',
  function() require('andrew.tests').pick() end,
  { desc = 'Find tests for this symbol (<CR> debug)' }
)
km.set('n', '<leader>fb', builtin.buffers, { desc = 'Find Buffers' })
km.set('n', '<leader>fr', builtin.oldfiles, { desc = 'Find Recent Files' })
km.set('n', '<leader>fm', builtin.marks, { desc = 'Find Marks' })
km.set('n', '<leader>fz', builtin.spell_suggest, { desc = 'Find Spelling Suggestions' })

-- Cheat sheet grouped by category; <CR> runs a normal-mode mapping.
km.set('n', '<leader>/', function() require('andrew.cheatsheet').pick() end, { desc = 'Show all keymaps' })
