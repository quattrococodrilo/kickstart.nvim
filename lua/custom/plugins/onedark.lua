-- OneDark.nvim
-- https://github.com/navarasu/onedark.nvim

-- Using vim.pack
vim.pack.add {
  'https://github.com/navarasu/onedark.nvim',
}
require('onedark').setup {
  style = 'darker',
}
require('onedark').load()
