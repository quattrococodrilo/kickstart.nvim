-- C# ftplugin: buffer-local style, OmniSharp LSP, and CSharpier formatting.
-- This file is loaded by Neovim for buffers with filetype=cs.

local bufnr = vim.api.nvim_get_current_buf()

-- Indentation / style for C# buffers.
vim.bo[bufnr].expandtab = true
vim.bo[bufnr].shiftwidth = 4
vim.bo[bufnr].tabstop = 4
vim.bo[bufnr].softtabstop = 4
vim.bo[bufnr].textwidth = 100

-- Register CSharpier for C# in conform.nvim from the ftplugin, keeping the
-- global conform setup in init.lua generic.
local conform_ok, conform = pcall(require, 'conform')
if conform_ok then
  conform.formatters_by_ft.cs = { 'csharpier' }

  -- The installed CSharpier (0.28.x) does not support conform.nvim's newer
  -- builtin invocation (`dotnet csharpier format --stdin-path ...`). Override
  -- it with the stable CLI shape for this version.
  conform.formatters.csharpier = {
    inherit = false,
    command = 'dotnet',
    args = { 'csharpier', '--write-stdout', '--loglevel', 'Error' },
    stdin = true,
  }
else
  vim.notify('conform.nvim is not available; C# format-on-save disabled', vim.log.levels.WARN)
end

-- Start OmniSharp only for C# buffers. This keeps the C# LSP setup local to
-- this ftplugin instead of adding omnisharp to the global servers table.
local function omnisharp_cmd()
  if vim.fn.executable 'OmniSharp' == 1 then
    return 'OmniSharp'
  end

  local mason_omnisharp = vim.fn.stdpath 'data' .. '/mason/bin/OmniSharp'
  if vim.fn.executable(mason_omnisharp) == 1 then
    return mason_omnisharp
  end

  if vim.fn.executable 'omnisharp' == 1 then
    return 'omnisharp'
  end

  return nil
end

local cmd = omnisharp_cmd()
if cmd then
  local root_dir = vim.fs.root(bufnr, {
    '*.slnx',
    '*.sln',
    '*.csproj',
    'omnisharp.json',
    'function.json',
    '.git',
  }) or vim.fn.getcwd()

  vim.lsp.start {
    name = 'omnisharp',
    cmd = {
      cmd,
      '-z',
      '--hostPID',
      tostring(vim.fn.getpid()),
      'DotNet:enablePackageRestore=false',
      '--encoding',
      'utf-8',
      '--languageserver',
    },
    root_dir = root_dir,
    capabilities = {
      workspace = {
        workspaceFolders = false,
      },
    },
    settings = {
      FormattingOptions = {
        EnableEditorConfigSupport = true,
        OrganizeImports = nil,
      },
      Sdk = {
        IncludePrereleases = true,
      },
    },
  }
else
  vim.notify('OmniSharp executable not found; C# LSP disabled', vim.log.levels.WARN)
end

-- Format C# with CSharpier before saving. If CSharpier is unavailable, conform
-- can fall back to LSP formatting.
local group = vim.api.nvim_create_augroup('CSharpFtplugin', { clear = false })
vim.api.nvim_clear_autocmds { group = group, buffer = bufnr }

vim.api.nvim_create_autocmd('BufWritePre', {
  group = group,
  buffer = bufnr,
  desc = 'Format C# with CSharpier before save',
  callback = function(args)
    local ok, c = pcall(require, 'conform')
    if not ok then
      return
    end

    c.format {
      bufnr = args.buf,
      timeout_ms = 3000,
      lsp_format = 'fallback',
    }
  end,
})
