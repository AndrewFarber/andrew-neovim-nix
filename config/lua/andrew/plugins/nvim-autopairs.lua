-- GitHub Repository: https://github.com/windwp/nvim-autopairs
-- Description: Auto pair plugin for Neovim
local autopairs = require('nvim-autopairs')

autopairs.setup({
  check_ts = true,
  ts_config = {
    lua = { 'string' },
  },
})
