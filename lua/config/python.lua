local M = {}

-- Keep virtualenv symlinks intact: resolving bin/python can lose the venv.
function M.interpreter(root)
  local selector = package.loaded["venv-selector"]
  local selected = selector and selector.python()
  if selected then
    return selected
  end
  local project = vim.fs.root(root or 0, { ".venv", ".git" })
  local fallback = vim.uv.fs_realpath(vim.fs.joinpath(vim.fn.stdpath("data"), "python-env"))
  for _, prefix in ipairs({
    vim.env.VIRTUAL_ENV or "",
    vim.env.CONDA_PREFIX or "",
    project and vim.fs.joinpath(project, ".venv") or "",
    fallback or "",
  }) do
    if prefix ~= "" then
      for _, suffix in ipairs({ "bin/python", "Scripts/python.exe", "python.exe" }) do
        local exe = vim.fs.joinpath(prefix, suffix)
        if vim.fn.executable(exe) == 1 then
          return exe
        end
      end
    end
  end
end

return M
