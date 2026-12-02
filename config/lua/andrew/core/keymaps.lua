-- [[ Keymaps ]]
-- Visual mappings use 'x', not 'v': 'v' also covers Select mode, where LSP
-- snippet placeholders live, and typing there must insert text.

local km = vim.keymap

-- Set leader key
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
km.set({ 'n', 'x' }, '<Space>', '<Nop>', { silent = true })

-- Clear highlights on search when pressing <Esc> in normal mode
km.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- Delete single character without copying into register
km.set('n', 'x', '"_x', { desc = 'Delete character to right' })
km.set('n', 'X', '"_X', { desc = 'Delete character to left' })

-- Vertical scroll then center
km.set('n', '<C-d>', '<C-d>zz', { desc = 'Page down' })
km.set('n', '<C-u>', '<C-u>zz', { desc = 'Page up' })

-- Stay in indent mode
km.set('x', '<', '<gv', { desc = 'Outdent' })
km.set('x', '>', '>gv', { desc = 'Indent' })

-- Paste over a selection without yanking it (:h v_P)
km.set('x', 'p', 'P', { desc = 'Paste' })

-- Window navigation
km.set('n', '<C-h>', '<C-w>h', { desc = 'Move to left window' })
km.set('n', '<C-j>', '<C-w>j', { desc = 'Move to window below' })
km.set('n', '<C-k>', '<C-w>k', { desc = 'Move to window above' })
km.set('n', '<C-l>', '<C-w>l', { desc = 'Move to right window' })

-- Quickfix navigation
km.set('n', ']q', '<cmd>cnext<CR>zz', { desc = 'Next quickfix' })
km.set('n', '[q', '<cmd>cprev<CR>zz', { desc = 'Prev quickfix' })

-- Window splits
km.set('n', '<leader>sv', '<cmd>vsplit<CR>', { desc = 'Vertical split' })
km.set('n', '<leader>sh', '<cmd>split<CR>', { desc = 'Horizontal split' })

-- Move lines up/down (silent, so the cmdline popup doesn't flash)
km.set('n', '<A-j>', '<cmd>m .+1<CR>==', { desc = 'Move line down' })
km.set('n', '<A-k>', '<cmd>m .-2<CR>==', { desc = 'Move line up' })
km.set('x', '<A-j>', ":m '>+1<CR>gv=gv", { silent = true, desc = 'Move selection down' })
km.set('x', '<A-k>', ":m '<-2<CR>gv=gv", { silent = true, desc = 'Move selection up' })
