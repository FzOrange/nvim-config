local function terminal(argv, binary)
  vim.cmd("belowright 12new")
  vim.bo.bufhidden = "wipe"
  local id = vim.fn.jobstart(argv, {
    term = true,
    on_exit = function()
      if binary then
        vim.fn.delete(binary)
      end
    end,
  })
  if id > 0 then
    vim.cmd.startinsert()
  end
end

local function run_python()
  local python = require("config.python").interpreter() or vim.fn.exepath("python3")
  if python == "" then
    python = vim.fn.exepath("python")
  end
  if vim.fn.executable(python) ~= 1 then
    return vim.notify("Select Python with :VenvSelect", vim.log.levels.ERROR)
  end
  vim.cmd.write()
  terminal({ python, vim.api.nvim_buf_get_name(0) })
end

local function run_c()
  local c = vim.bo.filetype == "c"
  local compilers = c and { "clang", "gcc", "cc" } or { "clang++", "g++", "c++" }
  local compiler = vim.iter(compilers):find(function(name)
    return vim.fn.executable(name) == 1
  end)
  if not compiler then
    return vim.notify("Install Clang or GCC", vim.log.levels.ERROR)
  end
  vim.cmd.write()
  local file = vim.api.nvim_buf_get_name(0)
  local binary = vim.fn.tempname() .. (vim.fn.has("win32") == 1 and ".exe" or "")
  local argv = { compiler, c and "-std=c11" or "-std=c++17", "-Wall", file, "-o", binary }
  local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
  vim.system(
    argv,
    { text = true },
    vim.schedule_wrap(function(result)
      if result.code ~= 0 then
        vim.fn.delete(binary)
        return vim.notify(result.stderr, vim.log.levels.ERROR)
      end
      if vim.api.nvim_get_current_win() ~= win or vim.api.nvim_get_current_buf() ~= buf then
        vim.fn.delete(binary)
        return vim.notify("Run cancelled: editor focus changed")
      end
      if result.stderr ~= "" then
        vim.notify(result.stderr, vim.log.levels.WARN)
      end
      terminal({ binary }, binary)
    end)
  )
end

return {
  {
    "LazyVim/LazyVim",
    keys = {
      { "<leader>rc", run_c, ft = { "c", "cpp" }, desc = "Compile and run file" },
      { "<leader>rp", run_python, ft = "python", desc = "Run Python file" },
    },
  },
}
