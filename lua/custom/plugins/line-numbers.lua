-- line-numbers.lua
-- Configuración de números de línea y toggle entre modos.
--
-- Modos disponibles:
--   "relative"  → solo números relativos a la línea del cursor
--   "number"    → solo números absolutos (estilo clásico)
--   "hybrid"    → absoluto en la línea actual + relativos en el resto
--                  (lo más útil para movers: ves la distancia Y la línea)
--
-- Atajo:
--   <leader>rn → cicla entre los tres modos
--
-- Nota: Kickstart ya activa `number = true` y `relativenumber = true`
-- por defecto (modo hybrid). Aquí lo dejamos explícito y añadimos el toggle.

local modes = { 'hybrid', 'relative', 'number' }
local current_mode = 'hybrid'

local function apply_mode(mode)
  if mode == 'relative' then
    vim.opt.number = false
    vim.opt.relativenumber = true
  elseif mode == 'number' then
    vim.opt.number = true
    vim.opt.relativenumber = false
  else -- hybrid
    vim.opt.number = true
    vim.opt.relativenumber = true
  end
end

vim.api.nvim_create_user_command('LineNumberMode', function(args)
  local arg = args.args
  if arg == '' then
    -- ciclar
    local idx = 1
    for i, m in ipairs(modes) do
      if m == current_mode then
        idx = i
        break
      end
    end
    current_mode = modes[(idx % #modes) + 1]
  else
    if vim.tbl_contains(modes, arg) then
      current_mode = arg
    else
      vim.notify(
        'Modo inválido: ' .. arg .. '. Usa: hybrid | relative | number',
        vim.log.levels.WARN
      )
      return
    end
  end
  apply_mode(current_mode)
  vim.notify('Line numbers: ' .. current_mode, vim.log.levels.INFO)
end, {
  nargs = '?',
  complete = function()
    return modes
  end,
  desc = 'Toggle line number mode (hybrid/relative/number)',
})

-- Mapeo: <leader>rn cicla el modo.
vim.keymap.set('n', '<leader>rn', function()
  vim.cmd('LineNumberMode')
end, { desc = 'Toggle line number mode' })

-- Estado inicial: hybrid (absoluto + relativo).
apply_mode(current_mode)
