-- Grouped keymap cheat sheet (<leader>/): every labeled mapping, sorted
-- into a few categories so the list reads top to bottom.
local M = {}

-- Display order of the categories.
local order = { 'Navigation', 'Review', 'Test', 'Edit', 'Git' }

-- Key prefix -> category. The longest matching prefix wins; an optional
-- third field limits the rule to keys first found in that mode. Anything
-- unmatched is Edit.
local rules = {
  -- Navigation: finding, jumping and moving between files and windows
  { '<leader>f', 'Navigation' },
  { '<leader>m', 'Navigation' },
  { '<leader>1', 'Navigation' },
  { '<leader>2', 'Navigation' },
  { '<leader>3', 'Navigation' },
  { '<leader>4', 'Navigation' },
  { '<leader>5', 'Navigation' },
  { '<leader>s', 'Navigation' },
  { '<leader>e', 'Navigation' },
  { '<leader>/', 'Navigation' },
  { 's', 'Navigation', 'n' },
  { 'S', 'Navigation', 'n' },
  { '<C-H>', 'Navigation' },
  { '<C-J>', 'Navigation' },
  { '<C-K>', 'Navigation' },
  { '<C-L>', 'Navigation' },
  { '<C-W>', 'Navigation' },
  { '<C-D>', 'Navigation' },
  { '<C-U>', 'Navigation', 'n' },
  { 'gd', 'Navigation' },
  { 'gO', 'Navigation' },
  { 'gri', 'Navigation' },
  { 'grt', 'Navigation' },
  { 'gx', 'Navigation' },
  { ']', 'Navigation', 'n' },
  { '[', 'Navigation', 'n' },
  { ']', 'Navigation', 'x' },
  { '[', 'Navigation', 'x' },

  -- Review: diffs, diagnostics, references and call graphs
  { '<leader>d', 'Review' },
  { '<leader>x', 'Review' },
  { '<leader>ci', 'Review' },
  { '<leader>co', 'Review' },
  { 'grr', 'Review' },
  { '<C-W>d', 'Review' },
  { '<C-W><C-D>', 'Review' },
  { ']d', 'Review' },
  { '[d', 'Review' },
  { ']D', 'Review' },
  { '[D', 'Review' },

  -- Test: running and debugging tests
  { '<leader>t', 'Test' },
  { '<leader>ft', 'Test' },
  { '<leader>b', 'Test' },
  { '<leader>B', 'Test' },
  { '<F', 'Test' },
  { '<S-F', 'Test' },
  { '<C-S-F', 'Test' },
  { ']x', 'Test' },
  { '[x', 'Test' },

  -- Edit: bracket keys that change text rather than move
  { '[<Space>', 'Edit' },
  { ']<Space>', 'Edit' },

  -- Git: hunks, blame, history
  { '<leader>g', 'Git' },
  { ']h', 'Git' },
  { '[h', 'Git' },
}

-- Neovim defaults that only point at :help, and autopairs internals.
local function noise(desc) return desc:find('^:help ') or desc:find('^autopairs ') end

-- Prefixes as nvim_get_keymap prints keys, longest first so the most
-- specific rule wins.
local function prefixes()
  local leader = vim.fn.keytrans(vim.g.mapleader or '\\')
  local list = {}
  for _, spec in ipairs(rules) do
    list[#list + 1] = { (spec[1]:gsub('<leader>', leader)), spec[2], spec[3] }
  end
  table.sort(list, function(a, b) return #a[1] > #b[1] end)
  return list
end

local function category(lhs, mode, list)
  for _, p in ipairs(list) do
    if vim.startswith(lhs, p[1]) and (not p[3] or p[3] == mode) then return p[2] end
  end
  return 'Edit'
end

local rank = {}
for i, name in ipairs(order) do
  rank[name] = i
end

-- One row per key + description; modes that share it are merged ("xo").
local function collect()
  local list = prefixes()
  local rows, seen = {}, {}
  for _, mode in ipairs({ 'n', 'x', 'o', 'i' }) do
    local maps = vim.list_extend(vim.api.nvim_get_keymap(mode), vim.api.nvim_buf_get_keymap(0, mode))
    for _, map in ipairs(maps) do
      if map.desc and map.desc ~= '' and not noise(map.desc) and not map.lhs:find('<Plug>') then
        -- Already printable, except the leader arrives as a bare space
        local lhs = map.lhs:gsub(' ', '<Space>')
        local id = lhs .. '\0' .. map.desc
        local row = seen[id]
        if row then
          if not row.mode:find(mode) then row.mode = row.mode .. mode end
        else
          row = { lhs = lhs, raw = map.lhs, desc = map.desc, mode = mode, cat = category(lhs, mode, list) }
          seen[id] = row
          rows[#rows + 1] = row
        end
      end
    end
  end
  table.sort(rows, function(a, b)
    if a.cat ~= b.cat then return rank[a.cat] < rank[b.cat] end
    return a.lhs:lower() < b.lhs:lower()
  end)
  return rows
end

function M.pick()
  local pickers = require('telescope.pickers')
  local finders = require('telescope.finders')
  local conf = require('telescope.config').values
  local actions = require('telescope.actions')
  local state = require('telescope.actions.state')
  local entry_display = require('telescope.pickers.entry_display')

  local rows = collect()

  -- Alternate the category colour per group so blocks stand apart.
  local width, hl, last, flip = { cat = 0, lhs = 0 }, {}, nil, false
  for _, r in ipairs(rows) do
    width.cat = math.max(width.cat, #r.cat)
    width.lhs = math.max(width.lhs, #r.lhs)
    if r.cat ~= last then
      flip, last = not flip, r.cat
    end
    hl[r.cat] = flip and 'Title' or 'Function'
  end

  local displayer = entry_display.create({
    separator = '  ',
    items = { { width = width.cat }, { width = 3 }, { width = width.lhs }, { remaining = true } },
  })

  pickers
    .new({}, {
      prompt_title = 'Keymaps',
      sorting_strategy = 'ascending',
      layout_config = { width = 0.8, prompt_position = 'top' },
      finder = finders.new_table({
        results = rows,
        entry_maker = function(r)
          return {
            value = r,
            ordinal = r.cat .. ' ' .. r.lhs .. ' ' .. r.desc,
            display = function()
              return displayer({
                { r.cat, hl[r.cat] },
                { r.mode, 'Comment' },
                { r.lhs, 'Constant' },
                r.desc,
              })
            end,
          }
        end,
      }),
      -- Keeps the grouped order until you type, then ranks by match.
      sorter = conf.generic_sorter({}),
      attach_mappings = function(prompt_bufnr)
        actions.select_default:replace(function()
          local entry = state.get_selected_entry()
          actions.close(prompt_bufnr)
          if entry and entry.value.mode:find('n') then
            local keys = vim.api.nvim_replace_termcodes(entry.value.raw, true, false, true)
            vim.schedule(function() vim.api.nvim_feedkeys(keys, 'm', false) end)
          end
        end)
        return true
      end,
    })
    :find()
end

M._collect = collect

return M
