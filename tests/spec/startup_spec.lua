-- Neovim starts cleanly and nothing in the config is broken: no startup
-- errors, every tool on PATH, and every filetype opens without errors (much
-- of the config only runs then: filetype plugins, treesitter, rustaceanvim).
local h = require('helpers')

describe('startup', function()
  it('starts without errors', function()
    assert.are.equal('', vim.v.errmsg)
    assert.are.same({}, h.message_errors())
  end)

  it('has every program it runs on PATH, with nothing else installed', function()
    local missing = {}
    for exe in vim.gsplit(os.getenv('ANDREW_EXECUTABLES') or '', ',', { trimempty = true }) do
      if vim.fn.executable(exe) == 0 then table.insert(missing, exe) end
    end
    assert.are.same({}, missing)
    assert.is_not.equal('', os.getenv('ANDREW_EXECUTABLES') or '', 'ANDREW_EXECUTABLES is not set')
  end)

  it('has a command on PATH for every language server it enables', function()
    for _, name in ipairs({ 'ty', 'ruff', 'gopls', 'vtsls', 'nixd', 'lua_ls' }) do
      local config = vim.lsp.config[name]
      assert(config, name .. ' has no config')
      assert(vim.lsp.is_enabled(name), name .. ' is not enabled')
      if type(config.cmd) == 'table' then
        assert(vim.fn.executable(config.cmd[1]) == 1, name .. ': ' .. config.cmd[1] .. ' is not on PATH')
      end
    end
  end)

  it('registers the debug adapters', function()
    local dap = require('dap')
    for _, adapter in ipairs({ 'python', 'go', 'pwa-node' }) do
      assert(dap.adapters[adapter], 'no ' .. adapter .. ' debug adapter')
    end
  end)

  it('sets up a neotest adapter for each language', function()
    local names = vim.tbl_map(function(a) return a.name end, require('neotest.config').adapters)
    table.sort(names)
    assert.are.same({ 'neotest-golang', 'neotest-jest', 'neotest-python', 'neotest-vitest', 'rustaceanvim' }, names)
  end)

  describe('opens each filetype', function()
    -- Language servers get their own tests (tests/integration); here they
    -- would only complain about the missing toolchains
    vim.lsp.enable({ 'ty', 'ruff', 'gopls', 'vtsls', 'nixd', 'lua_ls' }, false)

    -- rustaceanvim starts rust-analyzer itself (its settings are read at
    -- startup), which reports the missing Rust toolchain: expected here
    local function toolchain_missing(msg)
      return msg:find('Failed to load workspaces', 1, true) and msg:find('sysroot', 1, true)
    end

    local dir = vim.fn.tempname()
    vim.fn.mkdir(dir, 'p')

    local samples = {
      { 'main.py', 'python', 'def f():\n    return 1\n' },
      { 'main.go', 'go', 'package main\n\nfunc main() {}\n' },
      { 'go.mod', 'gomod', 'module example.com/m\n\ngo 1.22\n' },
      { 'main.ts', 'typescript', 'export const x: number = 1;\n' },
      { 'App.tsx', 'typescriptreact', 'export const App = () => <div />;\n' },
      { 'main.js', 'javascript', 'export const x = 1;\n' },
      { 'main.rs', 'rust', 'fn main() {}\n' },
      { 'init.lua', 'lua', 'local x = 1\nreturn x\n' },
      { 'default.nix', 'nix', '{ }: { }\n' },
      { 'data.json', 'json', '{ "a": 1 }\n' },
      { 'Cargo.toml', 'toml', '[package]\nname = "x"\n' },
      { 'README.md', 'markdown', '# Title\n\nText.\n' },
      { 'run.sh', 'sh', '#!/bin/sh\necho hi\n' },
    }

    for _, sample in ipairs(samples) do
      local name, filetype, content = sample[1], sample[2], sample[3]
      it(name, function()
        local path = dir .. '/' .. name
        vim.fn.writefile(vim.split(content, '\n'), path)
        local seen, stop = h.record_notifications()
        vim.v.errmsg = ''
        vim.cmd.edit(path)
        vim.wait(500)
        stop()
        assert.are.equal(filetype, vim.bo.filetype)
        assert.are.equal('', vim.v.errmsg)
        assert.are.same({}, vim.tbl_filter(function(msg) return not toolchain_missing(msg) end, seen))
        assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], 'no treesitter highlighting')
      end)
    end
  end)
end)
