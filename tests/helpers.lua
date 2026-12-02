-- Shared helpers for the specs. They run inside the packaged Neovim, with the
-- full config loaded, under plenary's busted (describe / it / assert).
local M = {}

-- Wait for `cond`, failing the test with `what` if it doesn't happen in time
function M.wait_for(cond, what, ms) assert(vim.wait(ms or 30000, cond, 100), 'timed out waiting for ' .. what) end

-- The mapping for `lhs` in `mode`, or nil
function M.map(mode, lhs)
  local m = vim.fn.maparg(lhs, mode, false, true)
  return not vim.tbl_isempty(m) and m or nil
end

function M.feed(keys) vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes(keys, true, false, true), 'x', false) end

-- Records notifications at WARN or above until `stop()` is called
function M.record_notifications()
  local seen, orig = {}, vim.notify
  vim.notify = function(msg, level, ...)
    if (level or vim.log.levels.INFO) >= vim.log.levels.WARN then table.insert(seen, tostring(msg)) end
    return orig(msg, level, ...)
  end
  return seen, function() vim.notify = orig end
end

-- Error lines in :messages (E123: ..., Error ...)
function M.message_errors()
  local out = vim.api.nvim_exec2('messages', { output = true }).output
  local errors = {}
  for line in vim.gsplit(out, '\n') do
    if line:match('^E%d+:') or line:match('Error') then table.insert(errors, line) end
  end
  return errors
end

-- Pass/fail counts over every neotest adapter
local function status_counts()
  local neotest = require('neotest')
  local total = { passed = 0, failed = 0, skipped = 0, running = 0 }
  for _, id in ipairs(neotest.state.adapter_ids()) do
    local counts = neotest.state.status_counts(id)
    for key in pairs(total) do
      total[key] = total[key] + (counts and counts[key] or 0)
    end
  end
  return total
end

--[[ The review workflow, end to end, in one language: open the fixture's
source file, find the tests for `welcome` (<leader>ft / <leader>tc), run
them, and debug one to a breakpoint inside `welcome`. Run with the fixture
project as the working directory and its toolchain on PATH.

opts = {
  language = 'Go',
  server = 'gopls',            -- the language server that must attach
  file = 'greet.go',           -- source file defining welcome
  cursor = { 11, 6 },          -- on the name `welcome` (row, 0-based col)
  tests = { ... },             -- expected test names (sorted)
  passed = 3,                  -- tests passed after running them
  breakpoint = { 'greet.go', 12 },
}
]]
function M.review_workflow(opts)
  local tests = require('andrew.tests')
  local found

  describe(opts.language .. ' review workflow', function()
    it('attaches ' .. opts.server, function()
      vim.cmd.edit(opts.file)
      M.wait_for(
        function() return #vim.lsp.get_clients({ bufnr = 0, name = opts.server }) > 0 end,
        opts.server .. ' to attach',
        60000
      )
    end)

    it('sets the LSP keymaps', function()
      for _, lhs in ipairs({ 'gd', 'grr', 'gri', 'grt', '<leader>fs', '<leader>fS', '<leader>ci', '<leader>co' }) do
        local m = M.map('n', lhs)
        assert(m and m.buffer == 1, lhs .. ' is not mapped for this buffer')
      end
    end)

    it('finds the tests for welcome, directly and through helpers', function()
      vim.api.nvim_win_set_cursor(0, opts.cursor)
      -- Language servers answer with nothing until they've indexed, so
      -- search again until the answer is complete, for up to 3 minutes
      local deadline = vim.uv.now() + 180000
      repeat
        local result
        tests.find(function(list) result = list end)
        M.wait_for(function() return result ~= nil end, 'the test search', 60000)
        found = result
        if #found >= #opts.tests then break end
        vim.wait(2000)
      until vim.uv.now() > deadline
      local names = vim.tbl_map(function(t) return t.name end, found)
      table.sort(names)
      assert.are.same(opts.tests, names)
    end)

    it('runs exactly those tests', function()
      local seen, stop = M.record_notifications()
      -- What <leader>tc does after its search (tested above): searching
      -- again would only test the language server's timing a second time.
      -- From the main loop: neotest (nvim-nio) runs inside a coroutine it is
      -- called from, which here is the test's, and would suspend it.
      vim.schedule(function()
        for _, test in ipairs(found) do
          tests.run(test.id)
        end
      end)
      M.wait_for(function()
        local c = status_counts()
        return c.running == 0 and c.passed + c.failed >= opts.passed
      end, 'the tests to finish', 120000)
      vim.wait(1000)
      stop()
      local c = status_counts()
      assert.are.same({ passed = opts.passed, failed = 0, skipped = 0 }, {
        passed = c.passed,
        failed = c.failed,
        skipped = c.skipped,
      }, table.concat(seen, '\n'))
    end)

    it('debugs a test to a breakpoint inside welcome', function()
      local dap = require('dap')
      vim.cmd.edit(opts.breakpoint[1])
      vim.api.nvim_win_set_cursor(0, { opts.breakpoint[2], 0 })
      dap.toggle_breakpoint()
      local stopped
      dap.listeners.after.event_stopped['andrew-tests'] = function(session)
        vim.defer_fn(function()
          local frame = session.current_frame
          stopped = frame and frame.source and { vim.fs.basename(frame.source.path or ''), frame.line } or {}
        end, 500)
      end
      -- From the main loop, like a keypress: called from inside a coroutine
      -- (plenary runs each test in one), nvim-dap takes it over to wait for
      -- the adapter's replies, and the test never gets control back
      vim.schedule(function() tests.run(found[1].id, 'dap') end)
      M.wait_for(function() return stopped ~= nil end, 'the debugger to stop', 120000)
      vim.schedule(function()
        if dap.session() then dap.terminate() end
      end)
      M.wait_for(function() return dap.session() == nil end, 'the debug session to end', 30000)
      assert.are.same({ vim.fs.basename(opts.breakpoint[1]), opts.breakpoint[2] }, stopped)
    end)
  end)
end

return M
