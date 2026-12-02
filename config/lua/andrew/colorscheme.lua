-- Colorscheme: run colorscheme_file when it exists (read at every startup, so
-- whoever writes it can switch themes without rebuilding Neovim), otherwise
-- use the fallback colorscheme.
local cfg = vim.g.andrew_neovim or {}

local file = cfg.colorscheme_file and vim.fn.expand(cfg.colorscheme_file)
if file and vim.fn.filereadable(file) == 1 then
  local ok, err = pcall(dofile, file)
  if ok then return end
  vim.notify('andrew-neovim: ' .. file .. ': ' .. err, vim.log.levels.WARN)
end

local name = cfg.colorscheme or 'habamax'
local ok, err = pcall(vim.cmd.colorscheme, name)
if not ok then
  vim.notify(('andrew-neovim: colorscheme %s: %s (is its plugin installed?)'):format(name, err), vim.log.levels.WARN)
end
