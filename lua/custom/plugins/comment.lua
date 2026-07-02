-- Comment.nvim
-- https://github.com/numToStr/Comment.nvim
--
-- Provides `gcc` / `gc` / `gbc` / `gb` to toggle comments on lines and
-- blocks. Works out of the box for Lua, Python, JS/TS, Go, Rust, etc.

vim.pack.add {
  'https://github.com/numToStr/Comment.nvim',
}
require('Comment').setup()