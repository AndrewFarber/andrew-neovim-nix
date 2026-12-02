-- Git helpers for reviewing a branch (diffview.lua, gitsigns.lua)
local M = {}

-- The repo of the current buffer (Neovim's working directory for buffers
-- without a file), or nil outside a repo
function M.root() return vim.fs.root(0, '.git') or vim.fs.root(vim.fn.getcwd(), '.git') end

local function git(root, args)
  local res = vim.system(vim.list_extend({ 'git' }, args), { text = true, cwd = root }):wait()
  return res.code == 0 and vim.trim(res.stdout) or nil
end

-- The branch a review compares against: the remote's default branch
-- (origin/HEAD), else a local main or master.
function M.base_branch(root)
  local remote_head = git(root, { 'symbolic-ref', '--quiet', '--short', 'refs/remotes/origin/HEAD' })
  if remote_head then return remote_head end
  for _, branch in ipairs({ 'main', 'master' }) do
    if git(root, { 'rev-parse', '--verify', '--quiet', branch }) then return branch end
  end
  return nil
end

-- The commit the current branch forked from, and the branch it's from
function M.merge_base(root)
  local base = M.base_branch(root)
  return base and git(root, { 'merge-base', 'HEAD', base }), base
end

return M
