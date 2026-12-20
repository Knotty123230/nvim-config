vim.keymap.set({ "n", "i" }, "<C-s>", "<Esc><cmd>write<cr>", { desc = "Зберегти" })
vim.keymap.set("n", "<F5>", function()
  local file = vim.api.nvim_buf_get_name(0)
  local ft = vim.bo.filetype
  local cwd = vim.fs.dirname(file)
  if file == "" or vim.bo.buftype ~= "" then return end
  local python = require("config.python")(cwd) or "python3"
  local cmd = ({
    python = { python, file },
    java = { "java", file },
    c = {
      "sh", "-c",
      [[cc -Wall -Wextra -g "$1" -o "$2" && exec "$2"]],
      "run-c", file, vim.fn.tempname(),
    },
    go = { "go", "run", vim.fs.root(0, { "go.mod" }) and "." or file },
    javascript = { "node", file },
  })[ft]
  if not cmd then return vim.notify("F5 підтримує Python, Java, Go, C та JavaScript") end
  vim.cmd.write()
  require("config.runner")(cmd, cwd, vim.fs.basename(file))
end, { desc = "Запустити програму" })
