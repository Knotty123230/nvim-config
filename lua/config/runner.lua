local api = vim.api

local function geometry()
  local cols, rows = vim.o.columns, vim.o.lines - vim.o.cmdheight
  local width, height = math.max(1, math.floor(cols * 0.8)), math.max(1, math.floor(rows * 0.7))
  return {
    relative = "editor",
    width = width, height = height,
    col = math.floor((cols - width - 2) / 2),
    row = math.floor((rows - height - 2) / 2),
  }
end

return function(cmd, cwd, filename)
  local buf = api.nvim_create_buf(false, true)
  vim.bo[buf].bufhidden = "wipe"
  local win = api.nvim_open_win(buf, true, vim.tbl_extend("force", geometry(), {
    style = "minimal", border = "rounded", zindex = 60,
    title = { { " ▶  " .. filename .. " ", "Title" } }, title_pos = "center",
    footer = " Виконується  ·  Ctrl+C перервати  ·  Esc навігація ",
    footer_pos = "center",
  }))
  vim.wo[win].winhl = "Normal:NormalFloat,FloatBorder:DiagnosticInfo"
  api.nvim_create_autocmd("VimResized", {
    buffer = buf,
    callback = function()
      if api.nvim_win_is_valid(win) then api.nvim_win_set_config(win, geometry()) end
    end,
  })
  local function close()
    if api.nvim_win_is_valid(win) then api.nvim_win_close(win, true) end
  end
  vim.keymap.set("n", "q", close, { buffer = buf })
  vim.keymap.set("t", "<Esc>", [[<C-\><C-n>]], { buffer = buf })
  local start = vim.uv.hrtime()
  local function finish(_, code)
    if not api.nvim_win_is_valid(win) or api.nvim_win_get_buf(win) ~= buf then return end
    local hl = code == 0 and "DiagnosticOk" or "DiagnosticError"
    local status = code == 0 and "✓ Готово" or ("Помилка · код " .. code)
    local elapsed = (vim.uv.hrtime() - start) / 1e9
    vim.wo[win].winhl = "Normal:NormalFloat,FloatBorder:" .. hl
    api.nvim_win_set_config(win, {
      footer = { { (" %s  ·  %.2f с  ·  q закрити "):format(status, elapsed), hl } },
    })
    if api.nvim_get_current_win() == win then vim.cmd.stopinsert() end
    vim.keymap.set({ "n", "t" }, "<Esc>", close, { buffer = buf })
    vim.keymap.set("t", "q", close, { buffer = buf })
  end
  local ok, job = pcall(vim.fn.jobstart, cmd, {
    term = true, cwd = cwd, on_exit = vim.schedule_wrap(finish),
  })
  if not ok or job <= 0 then
    close()
    vim.notify("Не вдалося запустити " .. cmd[1] .. ": " .. tostring(job), vim.log.levels.ERROR)
    return
  end
  vim.cmd.startinsert()
end
