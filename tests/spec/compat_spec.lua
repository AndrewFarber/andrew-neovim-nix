-- The parts of the config that rely on plugin internals or work around
-- plugin bugs. A plugin update can break these without any startup error.
local h = require('helpers')

-- A language server running inside Neovim that answers every request
local function fake_server(dispatchers)
  local closing = false
  return {
    request = function(method, _, callback)
      if method == 'initialize' then
        callback(nil, { capabilities = { referencesProvider = true } })
      else
        callback(nil, method == 'shutdown' and vim.NIL or { answered = method })
      end
      return true, 1
    end,
    notify = function(method)
      if method == 'exit' then dispatchers.on_exit(0, 15) end
    end,
    is_closing = function() return closing end,
    terminate = function() closing = true end,
  }
end

describe('nvim-nio fix (andrew/compat.lua)', function()
  it('still has something to fix', function()
    local path = vim.api.nvim_get_runtime_file('lua/nio/lsp.lua', false)[1]
    local source = table.concat(vim.fn.readfile(path), '\n')
    assert(
      source:find('client.request(method, params, cb, bufnr)', 1, true),
      'nvim-nio no longer calls client.request with a dot: delete the nio.lsp fix in andrew/compat.lua'
    )
  end)

  it('sends LSP requests through nio without deprecation warnings', function()
    local deprecated, orig = {}, vim.deprecate
    vim.deprecate = function(name, ...)
      table.insert(deprecated, name)
      return orig(name, ...)
    end
    local buf = vim.api.nvim_create_buf(true, false)
    local id = assert(vim.lsp.start({ name = 'fake', cmd = fake_server, root_dir = vim.uv.cwd() }, { bufnr = buf }))
    h.wait_for(function() return vim.lsp.get_client_by_id(id).initialized end, 'the fake server to start')

    local answer
    require('nio').run(function()
      local client = require('nio').lsp.get_client_by_id(id)
      local err, result = client.request.textDocument_references({
        -- vim.uri.from_buf since Neovim 0.13 (vim.uri_from_bufnr is deprecated)
        textDocument = { uri = (require('vim.uri').from_buf or vim.uri_from_bufnr)(buf) },
        position = { line = 0, character = 0 },
        context = { includeDeclaration = false },
      }, buf)
      answer = err or result
    end)
    h.wait_for(function() return answer ~= nil end, 'the answer')
    vim.deprecate = orig
    vim.lsp.get_client_by_id(id):stop(true)

    assert.are.same({ answered = 'textDocument/references' }, answer)
    assert.are.same({}, deprecated)
  end)
end)

describe('neotest internals (andrew/tests.lua)', function()
  it('has the client methods the test search uses', function()
    local client = require('neotest.client')(require('neotest.adapters')())
    for _, method in ipairs({ 'get_adapter', 'get_adapters', 'get_position', '_update_positions' }) do
      assert.are.equal('function', type(client[method]), 'neotest.Client:' .. method .. ' is gone')
    end
  end)

  it('registers the consumer', function()
    local consumer = require('neotest').tests
    assert(consumer, 'the tests consumer is not registered')
    assert.are.equal('function', type(consumer.start))
    assert.are.equal('function', type(consumer.test_at))
  end)
end)

describe('results_for_run_only (Vitest, Jest)', function()
  -- A run of test `a`, from an adapter that also reports `b` (as skipped)
  local all = { a = { status = 'passed' }, b = { status = 'skipped' } }
  local tree = {
    iter_nodes = function()
      local done = false
      return function()
        if done then return nil end
        done = true
        return 1, { data = function() return { id = 'a' } end }
      end
    end,
  }
  local adapter = require('andrew.tests').results_for_run_only({
    name = 'fake',
    build_spec = function()
      return {
        stream = function()
          return function() return all end
        end,
      }
    end,
    results = function() return all end,
  })

  it(
    'keeps only final results for the tests that ran',
    function() assert.are.same({ a = { status = 'passed' } }, adapter.results({}, {}, tree)) end
  )

  it('keeps only streamed results for the tests that ran', function()
    local spec = adapter.build_spec({ tree = tree })
    assert.are.same({ a = { status = 'passed' } }, spec.stream()())
  end)

  it('passes everything else through to the adapter', function() assert.are.equal('fake', adapter.name) end)
end)
