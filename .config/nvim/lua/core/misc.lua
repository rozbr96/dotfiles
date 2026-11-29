function ReloadConfig()
  for name, _ in pairs(package.loaded) do
    if name:match('^core') or name:match('^lsp') or name:match('^ui') or name:match('^git') then
      package.loaded[name] = nil
    end
  end
  dofile(vim.fn.stdpath('config') .. '/init.lua')
end

if vim.env.TERM == 'xterm-kitty' then
  vim.cmd([[autocmd UIEnter * if v:event.chan ==# 0 | call chansend(v:stderr, '\x1b[>1u') | endif]])
  vim.cmd([[autocmd UILeave * if v:event.chan ==# 0 | call chansend(v:stderr, '\x1b[<1u') | endif]])
end

vim.api.nvim_create_autocmd('FileType', {
  pattern = 'qf',
  callback = function(event)
    local function remove_qf_items()
      local qflist = vim.fn.getqflist()
      if #qflist == 0 then return end

      local mode = vim.fn.mode()
      local start_line, end_line

      if mode == 'v' or mode == 'V' then
        start_line = vim.fn.line('v')
        end_line = vim.fn.line('.')
        if start_line > end_line then
          start_line, end_line = end_line, start_line
        end

        vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', false)
      else
        start_line = vim.fn.line('.')
        end_line = start_line
      end

      for i = end_line, start_line, -1 do
        table.remove(qflist, i)
      end

      vim.fn.setqflist({}, 'r', { items = qflist })

      local new_line = math.min(start_line, #qflist)
      if new_line > 0 then
        vim.fn.cursor(new_line, 1)
      end
    end

    vim.keymap.set('n', 'dd', remove_qf_items, { buffer = event.buf, silent = true, desc = 'Remove quickfix item' })
    vim.keymap.set('v', 'd', remove_qf_items, { buffer = event.buf, silent = true, desc = 'Remove selected quickfix items' })
  end,
})
