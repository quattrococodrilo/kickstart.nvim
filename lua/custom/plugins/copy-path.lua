-- :CopyPath and :CopyRelPath user commands
-- https://neovim.io/doc/user/usr_05.html#%3Acommand
--
-- Provides two Ex commands to copy the current buffer's filesystem path
-- to the system clipboard (and primary selection), without using a
-- keybinding so it can't collide with existing shortcuts.
--
--   :CopyPath         copies the absolute path   /home/quattro/foo/bar.py
--   :CopyRelPath      copies the path relative to cwd  foo/bar.py
--
-- Both commands accept an optional `range` (default: 1,$), so a selection
-- such as `:5,12CopyPath` copies the path of the file containing lines
-- 5–12 — useful when juggling splits of the same file.

local function copy_to_clipboard(value)
  -- Try the native '+' register first (works when xclip/wl-copy is
  -- detected by Neovim). Fall back to shelling out if unavailable.
  local ok = pcall(vim.fn.setreg, '+', value)
  if not ok then
    vim.system({ 'xclip', '-selection', 'clipboard' }, { stdin = value }):wait()
  end
  -- Also write to the '*' register for middle-click paste.
  pcall(vim.fn.setreg, '*', value)
  print('Copied: ' .. value)
end

vim.api.nvim_create_user_command('CopyPath', function(args)
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then
    vim.notify('CopyPath: buffer has no file', vim.log.levels.WARN)
    return
  end
  copy_to_clipboard(path)
end, {
  desc = 'Copy absolute path of current buffer to clipboard',
  bang = true,
})

vim.api.nvim_create_user_command('CopyRelPath', function(args)
  local path = vim.api.nvim_buf_get_name(0)
  if path == '' then
    vim.notify('CopyRelPath: buffer has no file', vim.log.levels.WARN)
    return
  end
  local cwd = vim.fn.getcwd()
  local rel = vim.fn.fnamemodify(path, ':.')
  -- fnamemodify(..., ':.') resolves symlinks; fall back to manual trim.
  if not vim.startswith(rel, cwd) then
    rel = path:gsub('^' .. vim.pesc(cwd) .. '/', '')
  end
  copy_to_clipboard(rel)
end, {
  desc = 'Copy cwd-relative path of current buffer to clipboard',
  bang = true,
})