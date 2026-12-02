-- GitHub Repository: https://github.com/lewis6991/gitsigns.nvim
-- Description: Git integration for buffers (signs, hunk actions, blame).

-- Global git keymaps (always available for which-key)
vim.keymap.set('n', '<leader>gB', '<cmd>Gitsigns blame<cr>', { desc = 'Blame file' })

-- Signs against the branch's merge base instead of the index, so ]h/[h step
-- through everything the branch changed (in every buffer). Toggles back.
local compare_base = nil
vim.keymap.set('n', '<leader>gm', function()
  local gs = require('gitsigns')
  if compare_base then
    compare_base = nil
    gs.reset_base(true)
    vim.notify('Git signs: against the index')
    return
  end
  local git = require('andrew.git')
  local root = git.root()
  if not root then
    vim.notify('Not in a git repository', vim.log.levels.WARN)
    return
  end
  local commit, branch = git.merge_base(root)
  if not commit then
    vim.notify('No origin/HEAD, main or master to compare with', vim.log.levels.WARN)
    return
  end
  compare_base = commit
  gs.change_base(commit, true)
  vim.notify(('Git signs: against merge base with %s (%s)'):format(branch, commit:sub(1, 8)))
end, { desc = 'Toggle signs vs merge base' })

require('gitsigns').setup({
  signs = {
    add = { text = '+' },
    change = { text = '~' },
    delete = { text = '_' },
    topdelete = { text = '‾' },
    changedelete = { text = '~' },
  },
  on_attach = function(bufnr)
    local gs = package.loaded.gitsigns

    local function map(mode, l, r, opts)
      opts = opts or {}
      opts.buffer = bufnr
      vim.keymap.set(mode, l, r, opts)
    end

    -- Navigation
    map('n', ']h', function() gs.nav_hunk('next') end, { desc = 'Next hunk' })
    map('n', '[h', function() gs.nav_hunk('prev') end, { desc = 'Previous hunk' })

    -- Actions
    map('n', '<leader>gs', gs.stage_hunk, { desc = 'Stage hunk' })
    map('n', '<leader>gr', gs.reset_hunk, { desc = 'Reset hunk' })
    map(
      'x',
      '<leader>gs',
      function() gs.stage_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end,
      { desc = 'Stage hunk' }
    )
    map(
      'x',
      '<leader>gr',
      function() gs.reset_hunk({ vim.fn.line('.'), vim.fn.line('v') }) end,
      { desc = 'Reset hunk' }
    )
    map('n', '<leader>gp', gs.preview_hunk, { desc = 'Preview hunk' })
    map('n', '<leader>gb', function() gs.blame_line({ full = true }) end, { desc = 'Blame line' })
    map('n', '<leader>gd', gs.diffthis, { desc = 'Diff this' })
    map('n', '<leader>gD', function() gs.diffthis('~') end, { desc = 'Diff this ~' })
  end,
})
