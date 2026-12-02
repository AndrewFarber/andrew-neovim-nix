-- GitHub Repository: https://github.com/nvim-neotest/neotest
-- Description: Test runner framework with DAP integration
local neotest = require('neotest')
local results_for_run_only = require('andrew.tests').results_for_run_only

-- Each adapter claims only its own projects: neotest-jest and neotest-vitest
-- check package.json for their framework, so they live side by side. The
-- toolchains (python + pytest, go, node_modules, cargo) are the project's.
neotest.setup({
  adapters = {
    require('neotest-python')({
      dap = { justMyCode = false },
      runner = 'pytest',
    }),
    -- Default args minus -race, which needs cgo and a C compiler; debugging
    -- via nvim-dap-go (dap.lua)
    require('neotest-golang')({ go_test_args = { '-v', '-count=1' } }),
    results_for_run_only(require('neotest-vitest')({})),
    results_for_run_only(require('neotest-jest')({})),
    require('rustaceanvim.neotest'),
  },
  -- Lets <leader>tc / <leader>ft find tests and start discovery (andrew/tests.lua)
  consumers = {
    tests = require('andrew.tests').neotest_consumer,
  },
})

local km = vim.keymap

km.set('n', '<leader>tn', function() neotest.run.run() end, { desc = 'Run nearest test' })
km.set('n', '<leader>tf', function() neotest.run.run(vim.fn.expand('%')) end, { desc = 'Run file tests' })
km.set('n', '<leader>tT', function() neotest.run.run(vim.uv.cwd()) end, { desc = 'Run all tests' })
km.set('n', '<leader>tc', function() require('andrew.tests').run_all() end, { desc = 'Run tests for this symbol' })
km.set('n', '<leader>td', function() neotest.run.run({ strategy = 'dap' }) end, { desc = 'Debug nearest test' })
km.set('n', '<leader>tl', function() neotest.run.run_last() end, { desc = 'Run last test' })
km.set(
  'n',
  '<leader>tw',
  function() neotest.watch.toggle(vim.fn.expand('%')) end,
  { desc = 'Watch file tests (rerun on save)' }
)
km.set('n', '<leader>tx', function() neotest.run.stop() end, { desc = 'Stop test' })
km.set('n', '<leader>ts', function() neotest.summary.toggle() end, { desc = 'Toggle test summary' })
km.set('n', '<leader>to', function() neotest.output.open({ enter = true }) end, { desc = 'Show test output' })
km.set('n', '<leader>tO', function() neotest.output_panel.toggle() end, { desc = 'Toggle output panel' })

-- Failed tests. ]n/[n are taken by Neovim's treesitter selection (visual).
km.set('n', ']x', function() neotest.jump.next({ status = 'failed' }) end, { desc = 'Next failed test' })
km.set('n', '[x', function() neotest.jump.prev({ status = 'failed' }) end, { desc = 'Previous failed test' })
