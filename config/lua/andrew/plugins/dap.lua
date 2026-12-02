local km = vim.keymap
local dap = require('dap')
local dap_ui = require('dapui')
local dap_python = require('dap-python')

dap_ui.setup()

-- debugpy-adapter is on Neovim's PATH (from Nix); the program being debugged
-- still runs on the project's own python (virtualenv or PATH)
dap_python.setup('debugpy-adapter')
dap_python.test_runner = 'pytest'

-- Go: delve (dlv), used by neotest-golang to debug tests
require('dap-go').setup()

-- TypeScript / JavaScript: js-debug's DAP server, the "pwa-node" adapter
-- neotest-jest and neotest-vitest debug with. 127.0.0.1 on both ends, not
-- "localhost": that name may resolve to ::1 for one side and 127.0.0.1 for
-- the other, or not at all (the Nix sandbox has no /etc/hosts entry).
dap.adapters['pwa-node'] = {
  type = 'server',
  host = '127.0.0.1',
  port = '${port}',
  executable = { command = 'js-debug', args = { '${port}', '127.0.0.1' } },
}

-- Rust: rustaceanvim finds codelldb on Neovim's PATH by itself

local hint_buf = nil
local hint_win = nil

local close_dap_hint

local function show_dap_hint()
  -- A child session (js-debug starts one per test run) fires `initialized`
  -- too: replace the open hint rather than orphan it.
  close_dap_hint()
  local hint = ' F5:Continue  F9:Breakpoint  F10:StepOver  F11:StepInto  F12:StepOut  S-F5:Stop  C-S-F5:Restart '
  hint_buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(hint_buf, 0, -1, false, { hint })
  local width = #hint
  hint_win = vim.api.nvim_open_win(hint_buf, false, {
    relative = 'editor',
    row = 0,
    col = math.floor((vim.o.columns - width) / 2),
    width = width,
    height = 1,
    style = 'minimal',
    border = 'rounded',
    focusable = false,
  })
end

close_dap_hint = function()
  if hint_win and vim.api.nvim_win_is_valid(hint_win) then vim.api.nvim_win_close(hint_win, true) end
  if hint_buf and vim.api.nvim_buf_is_valid(hint_buf) then vim.api.nvim_buf_delete(hint_buf, { force = true }) end
  hint_win = nil
  hint_buf = nil
end

dap.listeners.after.event_initialized['dapui_config'] = function()
  dap_ui.open()
  show_dap_hint()
end
dap.listeners.before.event_terminated['dapui_config'] = function()
  close_dap_hint()
  dap_ui.close()
end
dap.listeners.before.event_exited['dapui_config'] = function()
  close_dap_hint()
  dap_ui.close()
end

-- VS Code's debugger keys. Many terminals send S-F5 as <F17> and C-S-F5 as
-- <F29>, so both spellings are mapped.
km.set('n', '<F5>', function() dap.continue() end, { desc = 'Debug continue' })
km.set('n', '<F9>', function() dap.toggle_breakpoint() end, { desc = 'Toggle breakpoint' })
km.set('n', '<F10>', function() dap.step_over() end, { desc = 'Debug step over' })
km.set('n', '<F11>', function() dap.step_into() end, { desc = 'Debug step into' })
km.set('n', '<F12>', function() dap.step_out() end, { desc = 'Debug step out' })
for _, key in ipairs({ '<S-F5>', '<F17>' }) do
  km.set('n', key, function() dap.terminate() end, { desc = 'Debug stop' })
end
for _, key in ipairs({ '<C-S-F5>', '<F29>' }) do
  km.set('n', key, function() dap.restart() end, { desc = 'Debug restart' })
end
km.set('n', '<Leader>b', function() dap.toggle_breakpoint() end, { desc = 'Toggle breakpoint' })
km.set(
  'n',
  '<Leader>B',
  function() dap.set_breakpoint(vim.fn.input('Breakpoint condition: ')) end,
  { desc = 'Conditional breakpoint' }
)
km.set('n', '<leader>tu', function() dap_ui.toggle() end, { desc = 'Toggle DAP UI' })
