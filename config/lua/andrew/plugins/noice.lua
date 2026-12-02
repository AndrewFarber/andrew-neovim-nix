-- GitHub Repository: https://github.com/folke/noice.nvim
-- Description: Experimental UI plugin for messages, cmdline, and the popupmenu
require('noice').setup({
  presets = {
    bottom_search = false, -- search in the popup cmdline too (true: classic bottom cmdline)
    command_palette = true, -- position the cmdline and popupmenu together
    long_message_to_split = true, -- long messages will be sent to a split
    inc_rename = false, -- enables an input dialog for inc-rename.nvim
    lsp_doc_border = false, -- add a border to hover docs and signature help
  },
})
