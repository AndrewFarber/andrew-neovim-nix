-- GitHub Repository: https://github.com/nvim-treesitter/nvim-treesitter
-- Description: Syntax tree parser

-- Files larger than this keep regex highlighting: parsing a huge (or
-- minified) file can freeze the editor
local max_filesize = 1024 * 1024

-- Enable treesitter highlighting for all filetypes with available parsers
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('andrew-treesitter', { clear = true }),
  callback = function(args)
    local stat = vim.uv.fs_stat(vim.api.nvim_buf_get_name(args.buf))
    if stat and stat.size > max_filesize then return end
    local ft = vim.bo[args.buf].filetype
    local lang = vim.treesitter.language.get_lang(ft) or ft
    if pcall(vim.treesitter.language.inspect, lang) then vim.treesitter.start(args.buf, lang) end
  end,
})

-- Textobjects (https://github.com/nvim-treesitter/nvim-treesitter-textobjects)
require('nvim-treesitter-textobjects').setup({
  select = {
    lookahead = true,
    include_surrounding_whitespace = false,
  },
  move = {
    set_jumps = false,
  },
})

local select_ts = function(query)
  return function()
    local buf = vim.api.nvim_get_current_buf()
    local ft = vim.bo[buf].filetype
    local lang = vim.treesitter.language.get_lang(ft) or ft
    if not pcall(vim.treesitter.language.inspect, lang) then return end
    require('nvim-treesitter-textobjects.select').select_textobject(query, 'textobjects')
  end
end

local move = require('nvim-treesitter-textobjects.move')

-- Select keymaps (parameters are aa/ia: ap/ip are Vim's paragraph objects)
local select_maps = {
  ['if'] = { query = '@function.inner', desc = 'Select inner function' },
  ['af'] = { query = '@function.outer', desc = 'Select outer function' },
  ['ac'] = { query = '@class.outer', desc = 'Select outer class' },
  ['ic'] = { query = '@class.inner', desc = 'Select inner class' },
  ['aa'] = { query = '@parameter.outer', desc = 'Select outer parameter' },
  ['ia'] = { query = '@parameter.inner', desc = 'Select inner parameter' },
  ['ai'] = { query = '@conditional.outer', desc = 'Select outer conditional' },
  ['ii'] = { query = '@conditional.inner', desc = 'Select inner conditional' },
  ['al'] = { query = '@loop.outer', desc = 'Select outer loop' },
  ['il'] = { query = '@loop.inner', desc = 'Select inner loop' },
}

for key, opts in pairs(select_maps) do
  vim.keymap.set({ 'x', 'o' }, key, select_ts(opts.query), { desc = opts.desc })
end

-- Move keymaps, LazyVim's layout: ]f function, ]c class, ]a parameter
-- (capital = end). ]c/[c and ]a/[a/]A/[A are also Neovim keys (next diff
-- change; :next, :previous, :last, :first), so they fall back to those in a
-- diff window or a buffer without a treesitter parser.
local function diff_change(key)
  return function() vim.cmd('normal! ' .. vim.v.count1 .. key) end
end

-- Normal mode only: switching files during an operator or a selection
-- makes no sense
local function arglist(cmd, counted)
  return function()
    if vim.fn.mode() ~= 'n' then return end
    vim.cmd((counted and vim.v.count1 or '') .. cmd)
  end
end

local move_maps = {
  -- goto_next_start
  { ']f', 'goto_next_start', '@function.outer', 'Next function start' },
  { ']c', 'goto_next_start', '@class.outer', 'Next class start', diff_change(']c') },
  { ']a', 'goto_next_start', '@parameter.inner', 'Next parameter', arglist('next', true) },
  { ']o', 'goto_next_start', '@local.scope', 'Next scope' },
  -- goto_next_end
  { ']F', 'goto_next_end', '@function.outer', 'Next function end' },
  { ']C', 'goto_next_end', '@class.outer', 'Next class end' },
  { ']A', 'goto_next_end', '@parameter.inner', 'Next parameter end', arglist('last') },
  -- goto_previous_start
  { '[f', 'goto_previous_start', '@function.outer', 'Previous function start' },
  { '[c', 'goto_previous_start', '@class.outer', 'Previous class start', diff_change('[c') },
  { '[a', 'goto_previous_start', '@parameter.inner', 'Previous parameter', arglist('previous', true) },
  { '[o', 'goto_previous_start', '@local.scope', 'Previous scope' },
  -- goto_previous_end
  { '[F', 'goto_previous_end', '@function.outer', 'Previous function end' },
  { '[C', 'goto_previous_end', '@class.outer', 'Previous class end' },
  { '[A', 'goto_previous_end', '@parameter.inner', 'Previous parameter end', arglist('first') },
  -- goto_next / goto_previous
  { ']i', 'goto_next_start', '@conditional.outer', 'Next conditional' },
  { '[i', 'goto_previous_start', '@conditional.outer', 'Previous conditional' },
}

-- Captures that live outside textobjects.scm, by query file
local query_group = { ['@local.scope'] = 'locals' }

for _, m in ipairs(move_maps) do
  local key, fn, query, desc, fallback = unpack(m)
  local group = query_group[query] or 'textobjects'
  vim.keymap.set({ 'n', 'x', 'o' }, key, function()
    if vim.wo.diff and (key == ']c' or key == '[c') then return fallback() end
    local ft = vim.bo.filetype
    local lang = vim.treesitter.language.get_lang(ft) or ft
    -- No parser, or a parser without this query file (markdown, json, toml)
    local ok, ts_query = pcall(vim.treesitter.query.get, lang, group)
    if not ok or not ts_query then return fallback and fallback() end
    move[fn](query, group)
  end, { desc = desc })
end
