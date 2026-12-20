return function(dir)
  local root = dir and vim.fs.root(dir, { ".venv" })
  for _, env in ipairs({ root and (root .. "/.venv") or "", vim.env.VIRTUAL_ENV or "" }) do
    if env ~= "" and vim.fn.executable(env .. "/bin/python") == 1 then
      return env .. "/bin/python"
    end
  end
end
