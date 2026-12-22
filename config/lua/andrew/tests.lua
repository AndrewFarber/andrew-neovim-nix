-- Tests for the symbol under the cursor (function, method, class,
-- interface, constant...), in any language neotest has an adapter for:
-- <leader>ft picks one to debug or run, <leader>tc runs them all.
local M = {}

-- Neovim 0.13 renamed vim.uri_to_bufnr / vim.uri_to_fname to vim.uri.to_buf /
-- vim.uri.to_fname and deprecates the old names; older Neovims only have those.
local vim_uri = require('vim.uri')
local uri_to_buf = vim_uri.to_buf or vim_uri.uri_to_bufnr
local uri_to_fname = vim_uri.to_fname or vim_uri.uri_to_fname

--[[ Tests for a symbol

Finds every reference to the symbol under the cursor (LSP references). A
reference inside a test that neotest knows about (any language with a
neotest adapter) is a hit. Any other reference is followed through the
function, method or type it sits in (LSP document symbols), up to
`max_depth` levels, so tests that reach the symbol through helpers count
too. Results are neotest positions, so they can be run or debugged directly.
]]

-- neotest has no public API to start itself or to look up the test at a
-- line, so a small consumer (neotest's extension point, registered in
-- plugins/neotest.lua) receives the client and does both.
function M.neotest_consumer(client)
  local nio = require('nio')

  local function has_tests(tree)
    for _, node in tree:iter_nodes() do
      if node:data().type == 'test' then return true end
    end
    return false
  end

  -- The innermost test containing `row` (0-based) of `path`, parsing the
  -- file first if needed. Async (runs in a nio task).
  local function test_at(path, row)
    local adapter_id = client:get_adapter(path) -- nil unless a test file
    if not adapter_id then return nil end
    local function lookup() return client:get_position(path, { adapter = adapter_id }) end
    local tree = lookup()
    if not tree or not has_tests(tree) then
      -- Not parsed yet, or parsed while the language server was still
      -- indexing (rustaceanvim asks rust-analyzer). Private, but the only
      -- way to parse one file on demand.
      client:_update_positions(path, { adapter = adapter_id })
      tree = lookup()
    end
    -- Just after neotest starts, a parsed file only lands in the tree once
    -- the project's first discovery has built it
    for _ = 1, 50 do
      if tree then break end
      nio.sleep(200)
      tree = lookup()
    end
    local best
    for _, node in (tree and tree:iter_nodes() or function() end) do
      local pos = node:data()
      if pos.type == 'test' and pos.range and pos.range[1] <= row and row <= pos.range[3] then
        if not best or pos.range[1] >= best.range[1] then best = pos end
      end
    end
    return best
  end

  return {
    start = function()
      nio.run(function() client:get_adapters() end)
    end,
    ---@param callback fun(position: table?) called on the main loop
    test_at = function(path, row, callback)
      nio.run(function()
        local ok, pos = pcall(test_at, path, row)
        vim.schedule(function() callback(ok and pos or nil) end)
      end)
    end,
  }
end

local function neotest_tests()
  local ok, neotest = pcall(require, 'neotest')
  return ok and neotest.tests or nil
end

-- Language servers answer references with nothing until they've indexed the
-- project, so track their $/progress work to say "still indexing" rather
-- than "no tests".
local busy = {} ---@type table<integer, table<string|integer, true>>
vim.api.nvim_create_autocmd('LspProgress', {
  group = vim.api.nvim_create_augroup('andrew-tests-progress', { clear = true }),
  callback = function(ev)
    local id, params = ev.data.client_id, ev.data.params
    local kind = params and params.value and params.value.kind
    busy[id] = busy[id] or {}
    if kind == 'begin' then
      busy[id][params.token] = true
    elseif kind == 'end' then
      busy[id][params.token] = nil
    end
  end,
})
-- Forget a client's progress once it has stopped (one that dies mid-progress
-- never sends 'end'). Scheduled: during LspDetach the client still exists.
vim.api.nvim_create_autocmd('LspDetach', {
  group = vim.api.nvim_create_augroup('andrew-tests-progress-detach', { clear = true }),
  callback = function(ev)
    local id = ev.data.client_id
    vim.schedule(function()
      local client = vim.lsp.get_client_by_id(id)
      if not client or client:is_stopped() then busy[id] = nil end
    end)
  end,
})

local function indexing(client) return client and busy[client.id] and next(busy[client.id]) ~= nil end

local function none_found(what, client)
  if indexing(client) then
    vim.notify(
      ('No tests found for %s yet: %s is still indexing, try again shortly'):format(what, client.name),
      vim.log.levels.WARN
    )
  else
    vim.notify('No tests found for ' .. what, vim.log.levels.WARN)
  end
end

-- Some language servers (vtsls) only report symbols for files they have
-- open, so load a file the search reaches into a hidden (unlisted) buffer;
-- setting its filetype attaches the language servers. The buffers stay
-- loaded on purpose: unloading them closes the files in vtsls, and the next
-- search then misses tests reached through helpers (tests/integration
-- typescript fails).
local function open_hidden(uri)
  local buf = uri_to_buf(uri)
  if not vim.api.nvim_buf_is_loaded(buf) then vim.fn.bufload(buf) end
  if vim.bo[buf].filetype == '' then vim.bo[buf].filetype = vim.filetype.match({ buf = buf }) or '' end
  return buf
end

local Kind = vim.lsp.protocol.SymbolKind
local CALLABLE = { [Kind.Function] = true, [Kind.Method] = true, [Kind.Constructor] = true }
local TYPE = { [Kind.Class] = true, [Kind.Struct] = true, [Kind.Interface] = true, [Kind.Enum] = true }
local SCOPE = { [Kind.File] = true, [Kind.Module] = true, [Kind.Namespace] = true, [Kind.Package] = true }

-- A symbol's full range: DocumentSymbol has `range`, the flat
-- SymbolInformation some servers return has `location.range`
local function range_of(sym) return sym.range or (sym.location and sym.location.range) end

local function contains(range, row) return range and range.start.line <= row and row <= range['end'].line end

-- Symbols from outermost to innermost whose range contains `row`
local function symbol_chain(symbols, row, chain)
  symbols = symbols or {}
  if not chain and symbols[1] and symbols[1].location then
    -- Flat SymbolInformation[]: no nesting, so order the containing symbols
    -- by size, largest (outermost) first
    local flat = vim.tbl_filter(function(sym) return contains(range_of(sym), row) end, symbols)
    local function span(sym)
      local r = range_of(sym)
      return (r['end'].line - r.start.line) * 1e6 + (r['end'].character - r.start.character)
    end
    table.sort(flat, function(a, b) return span(a) > span(b) end)
    return flat
  end
  chain = chain or {}
  for _, sym in ipairs(symbols) do
    if contains(range_of(sym), row) then
      table.insert(chain, sym)
      return symbol_chain(sym.children, row, chain)
    end
  end
  return chain
end

-- What a reference at `row` belongs to: the innermost function or method,
-- else the innermost type, else the innermost symbol that isn't a module
-- (e.g. a TypeScript `const handler = () => ...`).
local function owner_of(symbols, row)
  local chain = symbol_chain(symbols, row)
  for _, wanted in ipairs({ CALLABLE, TYPE }) do
    for i = #chain, 1, -1 do
      if wanted[chain[i].kind] then return chain[i] end
    end
  end
  for i = #chain, 1, -1 do
    if not SCOPE[chain[i].kind] then return chain[i] end
  end
end

---@class andrew.Test
---@field id string neotest position id
---@field name string the id without the file path, for display
---@field path string
---@field lnum integer 1-based

---@param callback fun(tests: andrew.Test[], client: vim.lsp.Client)
---@param max_depth? integer
function M.find(callback, max_depth)
  max_depth = max_depth or 3
  local bufnr = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = bufnr, method = 'textDocument/references' })[1]
  if not client then
    vim.notify('No language server with references for this buffer', vim.log.levels.WARN)
    return
  end
  local consumer = neotest_tests()
  if not consumer then
    vim.notify('neotest is not set up', vim.log.levels.WARN)
    return
  end
  consumer.start()

  local found, seen, symbols_by_uri, pending = {}, {}, {}, 0

  local function step_done()
    pending = pending - 1
    if pending == 0 then
      local list = vim.tbl_values(found)
      table.sort(list, function(a, b) return a.id < b.id end)
      callback(list, client)
    end
  end

  local visit

  local function follow(uri, row, depth)
    if depth >= max_depth then return end
    local function go(symbols)
      local owner = owner_of(symbols, row)
      if owner then -- none at module level: an import, say
        visit(uri, (owner.selectionRange or range_of(owner)).start, depth + 1)
      end
    end
    if symbols_by_uri[uri] then return go(symbols_by_uri[uri]) end
    pending = pending + 1
    local file_buf = open_hidden(uri)
    local sent = client:request('textDocument/documentSymbol', { textDocument = { uri = uri } }, function(_, result)
      symbols_by_uri[uri] = result or {}
      go(symbols_by_uri[uri])
      step_done()
    end, file_buf)
    -- Not sent (the server stopped): the handler will never run
    if not sent then step_done() end
  end

  local function classify(uri, row, depth)
    local path = uri_to_fname(uri)
    path = vim.uv.fs_realpath(path) or path
    pending = pending + 1
    consumer.test_at(path, row, function(pos)
      if pos then
        found[pos.id] = {
          id = pos.id,
          name = vim.startswith(pos.id, pos.path .. '::') and pos.id:sub(#pos.path + 3) or pos.name,
          path = pos.path,
          lnum = pos.range[1] + 1,
        }
      else
        follow(uri, row, depth)
      end
      step_done()
    end)
  end

  visit = function(uri, position, depth)
    local key = ('%s:%d:%d'):format(uri, position.line, position.character)
    if seen[key] then return end
    seen[key] = true
    pending = pending + 1
    local params = {
      textDocument = { uri = uri },
      position = position,
      context = { includeDeclaration = false },
    }
    local sent = client:request('textDocument/references', params, function(_, locations)
      for _, loc in ipairs(locations or {}) do
        classify(loc.uri, loc.range.start.line, depth)
      end
      step_done()
    end, bufnr)
    if not sent then step_done() end
  end

  -- Depth 0 is the symbol itself; each helper followed adds one, so up to
  -- `max_depth` levels of helpers are searched
  local cursor = vim.lsp.util.make_position_params(0, client.offset_encoding)
  visit(cursor.textDocument.uri, cursor.position, 0)
end

-- Run (or debug, strategy = 'dap') a test by neotest id
function M.run(id, strategy) require('neotest').run.run({ id, strategy = strategy }) end

-- Wraps a neotest adapter so it only reports results for the tests that
-- were run. Vitest and Jest, asked to run one test, report the file's other
-- tests as skipped, so running several tests one by one (<leader>tc, or
-- <C-r> on marked tests in <leader>ft) would leave all but the last marked
-- skipped. Filters both streamed and final results.
function M.results_for_run_only(adapter)
  local function keep(results, ran)
    local kept = {}
    for id, result in pairs(results or {}) do
      if ran[id] then kept[id] = result end
    end
    return kept
  end
  local function ids(tree)
    local ran = {}
    for _, node in tree:iter_nodes() do
      ran[node:data().id] = true
    end
    return ran
  end
  return setmetatable({
    build_spec = function(args)
      local spec = adapter.build_spec(args)
      if spec and spec.stream and args.tree then
        local ran, stream = ids(args.tree), spec.stream
        spec.stream = function(...)
          local next_results = stream(...)
          return function() return keep(next_results(), ran) end
        end
      end
      return spec
    end,
    results = function(spec, result, tree) return keep(adapter.results(spec, result, tree), ids(tree)) end,
  }, { __index = adapter })
end

local function test_names(tests)
  return table.concat(vim.tbl_map(function(t) return t.name end, tests), ', ')
end

-- Run every test for the symbol under the cursor
function M.run_all()
  local symbol = vim.fn.expand('<cword>')
  M.find(function(tests, client)
    if #tests == 0 then
      none_found(symbol, client)
      return
    end
    vim.notify(('Running %d test(s): %s'):format(#tests, test_names(tests)))
    for _, test in ipairs(tests) do
      M.run(test.id)
    end
  end)
end

-- Pick from the tests for the symbol under the cursor:
--   <CR>  debug the test       <C-r>  run it (or all marked with <Tab>)
--   <C-o> open the test
function M.pick()
  local symbol = vim.fn.expand('<cword>')
  M.find(function(tests, client)
    if #tests == 0 then
      none_found(symbol, client)
      return
    end
    local pickers = require('telescope.pickers')
    local finders = require('telescope.finders')
    local conf = require('telescope.config').values
    local actions = require('telescope.actions')
    local action_state = require('telescope.actions.state')

    local function chosen(prompt_bufnr)
      local multi = action_state.get_current_picker(prompt_bufnr):get_multi_selection()
      if #multi > 0 then return multi end
      return { action_state.get_selected_entry() }
    end

    pickers
      .new({}, {
        prompt_title = ('Tests for %s  (<CR> debug, <C-r> run, <C-o> open)'):format(symbol),
        finder = finders.new_table({
          results = tests,
          entry_maker = function(test)
            local rel = vim.fn.fnamemodify(test.path, ':.')
            local display = ('%s  %s:%d'):format(test.name, rel, test.lnum)
            return { value = test, display = display, ordinal = display, filename = test.path, lnum = test.lnum }
          end,
        }),
        sorter = conf.generic_sorter({}),
        previewer = conf.qflist_previewer({}),
        attach_mappings = function(prompt_bufnr, map)
          actions.select_default:replace(function()
            local entry = action_state.get_selected_entry()
            if not entry then return end -- the prompt filtered out every test
            local test = entry.value
            actions.close(prompt_bufnr)
            M.run(test.id, 'dap')
          end)
          map({ 'i', 'n' }, '<C-r>', function()
            local entries = chosen(prompt_bufnr)
            actions.close(prompt_bufnr)
            for _, entry in ipairs(entries) do
              M.run(entry.value.id)
            end
          end)
          map({ 'i', 'n' }, '<C-o>', function()
            local entry = action_state.get_selected_entry()
            if not entry then return end
            local test = entry.value
            actions.close(prompt_bufnr)
            vim.cmd.edit(vim.fn.fnameescape(test.path))
            vim.api.nvim_win_set_cursor(0, { test.lnum, 0 })
          end)
          return true
        end,
      })
      :find()
  end)
end

return M
