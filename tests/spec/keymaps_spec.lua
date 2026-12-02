-- The keymaps: each one exists, Neovim keys the config deliberately leaves
-- alone stay unmapped, and the keys that share a built-in fall back to it.
local h = require('helpers')

local function desc(mode, lhs)
  local m = h.map(mode, lhs)
  return m and m.desc
end

describe('keymaps', function()
  it('maps every documented key', function()
    local expected = {
      -- Editing and windows
      { 'n', '<leader>cf', 'Format buffer' },
      { 'n', '<leader>sv', 'Vertical split' },
      { 'n', '<leader>sh', 'Horizontal split' },
      { 'n', '<M-j>', 'Move line down' },
      { 'n', '<M-k>', 'Move line up' },
      { 'n', ']q', 'Next quickfix' },
      { 'n', '<leader>/', 'Show all keymaps' },
      -- Navigation
      { 'n', 's', 'Flash' },
      { 'n', 'S', 'Flash Treesitter' },
      { 'n', '<leader>e', 'File Explorer' },
      { 'n', '<leader>ma', 'Harpoon add' },
      { 'n', '<leader>ml', 'Harpoon list' },
      { 'n', '<leader>1', 'Harpoon 1' },
      -- Find
      { 'n', '<leader>ff', 'Find Files' },
      { 'n', '<leader>fg', 'Find Grep' },
      { 'n', '<leader>fw', 'Find Word (or selection)' },
      { 'n', '<leader>fR', 'Resume last picker' },
      { 'n', '<leader>ft', 'Find tests for this symbol (<CR> debug)' },
      -- Treesitter moves and textobjects (LazyVim's layout)
      { 'n', ']f', 'Next function start' },
      { 'n', ']c', 'Next class start' },
      { 'n', ']a', 'Next parameter' },
      { 'n', ']o', 'Next scope' },
      { 'n', ']i', 'Next conditional' },
      { 'o', 'af', 'Select outer function' },
      { 'o', 'ac', 'Select outer class' },
      { 'o', 'aa', 'Select outer parameter' },
      -- Git
      { 'n', '<leader>gB', 'Blame file' },
      { 'n', '<leader>gm', 'Toggle signs vs merge base' },
      { 'n', '<leader>dv', 'Diff view (uncommitted)' },
      { 'n', '<leader>dm', 'Diff branch vs merge base' },
      -- Tests
      { 'n', '<leader>tn', 'Run nearest test' },
      { 'n', '<leader>tc', 'Run tests for this symbol' },
      { 'n', '<leader>tT', 'Run all tests' },
      { 'n', '<leader>tw', 'Watch file tests (rerun on save)' },
      { 'n', '<leader>tO', 'Toggle output panel' },
      { 'n', ']x', 'Next failed test' },
      { 'n', '[x', 'Previous failed test' },
      -- Debugger (VS Code's keys, both spellings of the shifted ones)
      { 'n', '<F5>', 'Debug continue' },
      { 'n', '<F9>', 'Toggle breakpoint' },
      { 'n', '<F10>', 'Debug step over' },
      { 'n', '<S-F5>', 'Debug stop' },
      { 'n', '<F17>', 'Debug stop' },
      { 'n', '<C-S-F5>', 'Debug restart' },
      { 'n', '<F29>', 'Debug restart' },
      -- Diagnostics
      { 'n', '<leader>xx', 'Diagnostics (Trouble)' },
    }
    for _, key in ipairs(expected) do
      assert.are.equal(key[3], desc(key[1], key[2]), ('%s %s'):format(key[1], key[2]))
    end
  end)

  it("leaves Neovim's own keys alone", function()
    local free = {
      -- Select mode is where snippet placeholders live: typing must insert
      { 's', '<Space>' },
      { 's', 'p' },
      { 's', '<' },
      -- Paragraph textobjects
      { 'o', 'ap' },
      { 'o', 'ip' },
      -- Next misspelling, put with indent
      { 'n', ']s' },
      { 'n', ']p' },
      -- Next tab, insert at last insert (LSP keys stay off them)
      { 'n', 'gt' },
      { 'n', 'gi' },
    }
    for _, key in ipairs(free) do
      assert.is_nil(h.map(key[1], key[2]), ('%s %s should not be mapped'):format(key[1], key[2]))
    end
  end)

  it('keeps the default LSP keys', function()
    for _, lhs in ipairs({ 'grn', 'gra', 'grr', 'gri', 'grt', 'grx', 'gO' }) do
      assert(h.map('n', lhs), lhs .. ' is not mapped')
    end
  end)

  it('jumps between diff changes with ]c in a diff window', function()
    vim.cmd('enew')
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three', 'four', 'five', 'six' })
    vim.cmd('diffthis | vnew')
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'TWO', 'three', 'four', 'FIVE', 'six' })
    vim.cmd('diffthis')
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    h.feed(']c')
    assert.are.equal(2, vim.fn.line('.'))
    h.feed(']c')
    assert.are.equal(5, vim.fn.line('.'))
    vim.cmd('diffoff! | only')
  end)

  it('moves through the argument list with ]a / [a where there is no parser', function()
    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, 'p')
    for _, name in ipairs({ 'one.txt', 'two.txt' }) do
      vim.fn.writefile({ name }, dir .. '/' .. name)
    end
    vim.cmd.args(dir .. '/one.txt', dir .. '/two.txt')
    h.feed(']a')
    assert.are.equal('two.txt', vim.fn.expand('%:t'))
    h.feed('[a')
    assert.are.equal('one.txt', vim.fn.expand('%:t'))
  end)

  it('pastes over a selection without yanking it', function()
    vim.cmd('enew')
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'keep replace' })
    vim.fn.setreg('"', 'keep')
    vim.api.nvim_win_set_cursor(0, { 1, 5 })
    h.feed('viwp')
    assert.are.equal('keep keep', vim.api.nvim_get_current_line())
    assert.are.equal('keep', vim.fn.getreg('"'))
  end)
end)
