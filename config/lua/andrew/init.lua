-- Entry point: require('andrew'). Settings from the Nix module arrive in
-- vim.g.andrew_neovim before this runs.

require('andrew.compat')
require('andrew.core.options')
require('andrew.core.keymaps')

-- Plugins (installed by Nix)
require('andrew.plugins.dap')
require('andrew.plugins.diffview')
require('andrew.plugins.flash')
require('andrew.plugins.gitsigns')
require('andrew.plugins.harpoon')
require('andrew.plugins.lazydev')
require('andrew.plugins.lualine')
require('andrew.plugins.noice')
require('andrew.plugins.nvim-autopairs')
require('andrew.plugins.blink-cmp')
require('andrew.plugins.conform')
require('andrew.plugins.neotest')
require('andrew.plugins.nvim-lspconfig')
require('andrew.plugins.nvim-treesitter')
require('andrew.plugins.oil')
require('andrew.plugins.telescope')
require('andrew.plugins.trouble')
require('andrew.plugins.nvim-surround')
require('andrew.plugins.which-key')

require('andrew.colorscheme')
