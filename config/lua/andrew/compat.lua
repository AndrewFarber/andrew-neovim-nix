-- Fixes for plugins not yet updated for this Neovim. Each one checks that the
-- code it fixes is still there, so it stops doing anything once the plugin
-- is fixed upstream; delete it then.

-- nvim-nio (neotest's async library) calls client.request / notify /
-- supports_method with a dot, which Neovim 0.12 deprecates, so rustaceanvim's
-- test discovery prints a deprecation warning every session. Load nio.lsp
-- with colon calls instead. (A Nix patch can't do this: neotest brings its
-- own copy of nvim-nio as a Lua dependency, and that copy wins.)
package.preload['nio.lsp'] = function(modname)
  -- The copy require would pick: package.path (neotest's) first
  local path = package.searchpath(modname, package.path) or vim.api.nvim_get_runtime_file('lua/nio/lsp.lua', false)[1]
  local source = path and table.concat(vim.fn.readfile(path), '\n')
  if not source then error('nio.lsp not found') end
  -- Unchanged (fixed upstream) is fine: it loads as is
  local fixed = source
    :gsub('client%.request%(method, params, cb, bufnr%)', 'client:request(method, params, cb, bufnr)')
    :gsub('client%.supports_method%(method, opts%)', 'client:supports_method(method, opts and opts.bufnr)')
    :gsub('client%.notify%(method, params%)', 'client:notify(method, params)')
  return assert(load(fixed, '@' .. path))(modname)
end
