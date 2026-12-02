local diffview = require('diffview')

diffview.setup({
  use_icons = true,
  view = {
    default = { layout = 'diff2_horizontal' },
    merge_tool = { layout = 'diff3_mixed' },
    file_history = { layout = 'diff2_horizontal' },
  },
  keymaps = {
    file_panel = {
      ['<CR>'] = require('diffview.actions').focus_entry,
    },
  },
})

local map = vim.keymap.set
map('n', '<leader>dv', '<cmd>DiffviewOpen<cr>', { desc = 'Diff view (uncommitted)' })

-- Review the current branch: everything since it forked from the default
-- branch. --imply-local shows the working-tree files on the right, so LSP
-- navigation (gd, grr, gri) works inside the review.
map('n', '<leader>dm', function()
  local git = require('andrew.git')
  local root = git.root()
  if not root then
    vim.notify('Not in a git repository', vim.log.levels.WARN)
    return
  end
  local base = git.base_branch(root)
  if not base then
    vim.notify('No origin/HEAD, main or master to compare with', vim.log.levels.WARN)
    return
  end
  vim.cmd(('DiffviewOpen %s...HEAD --imply-local -C%s'):format(base, vim.fn.fnameescape(root)))
end, { desc = 'Diff branch vs merge base' })
map('n', '<leader>df', '<cmd>DiffviewFileHistory %<cr>', { desc = 'Diff file history' })
map('n', '<leader>dh', '<cmd>DiffviewFileHistory<cr>', { desc = 'Diff repo history' })
map('n', '<leader>dc', '<cmd>DiffviewClose<cr>', { desc = 'Diff close' })
