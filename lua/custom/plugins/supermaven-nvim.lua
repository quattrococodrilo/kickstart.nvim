-- Supermaven-nvim
-- https://github.com/supermaven-inc/supermaven-nvim
--
-- AI inline completion using Supermaven. On first launch you'll be prompted
-- with :SupermavenUseFree (free tier) or to activate a Pro subscription.
--
-- Keymaps (defaults): <Tab> accept, <C-]> clear, <C-j> accept_word.
-- Logs live at stdpath('cache') .. '/supermaven-nvim.log' — open with
-- :SupermavenShowLog, clear with :SupermavenClearLog.

vim.pack.add {
  'https://github.com/supermaven-inc/supermaven-nvim',
}
require('supermaven-nvim').setup({
  keymaps = {
    accept_suggestion = '<C-l>',
    clear_suggestion = '<C-]>',
    accept_word = '<C-j>',
  },
  ignore_filetypes = {},
  color = {
    suggestion_color = '#6CC644',
    cterm = 114,
  },
  log_level = 'info',
  disable_inline_completion = false,
  disable_keymaps = false,
})
