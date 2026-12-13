return {
  { "nvim-treesitter/nvim-treesitter", opts = { ensure_installed = { "cpp" } } },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Let Mason provide clangd only when it is missing from PATH.
        clangd = { mason = vim.fn.executable("clangd") == 0 },
        ty = {
          before_init = function(_, config)
            local python = vim.tbl_get(config.settings or {}, "python", "pythonPath")
              or require("config.python").interpreter(config.root_dir)
            if python then
              config.settings = vim.tbl_deep_extend("force", config.settings or {}, {
                ty = { configuration = { environment = { python = python } } },
              })
            end
          end,
        },
      },
    },
  },
}
