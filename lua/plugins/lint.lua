return {
  "mfussenegger/nvim-lint",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local lint = require("lint")

    lint.linters_by_ft = {
      cpp = { "cpplint", "clangtidy" },
      c = { "cpplint", "clangtidy" },
      sql = { "sqlfluff" },
    }

    lint.linters.sqlfluff = {
      name = "sqlfluff",
      cmd = "sqlfluff",
      stdin = false,
      args = {
        "lint",
        "--format=json",
        "--dialect=postgres",
      },
      stream = "stderr",
      ignore_exitcode = true,
      parser = require("lint.parser").from_errorformat("%f:%l:%c: %m", {}),
    }

    lint.linters.cpplint = {
      name = "cpplint",
      cmd = "cpplint",
      stdin = false,
      args = {
        "--linelength=35", -- -whitespace ignores this rule
        "--filter=-build/include_subdir,-legal/copyright,-build/include_order,-whitespace,-readability/todo,-build/c++11,-build/c++17",
      },
      stream = "stderr",
      ignore_exitcode = true,
      parser = require("lint.parser").from_errorformat("%f:%l:  %m", {}),
    }

    lint.linters.clangtidy = function()
      local linter = vim.deepcopy(require("lint.linters.clangtidy"))

      linter.cmd = vim.fn.exepath("clang-tidy")

      local filename = vim.api.nvim_buf_get_name(0)

      local config_root = vim.fs.root(filename, ".clang-tidy")

      local root = vim.fs.root(filename, ".git") or vim.fs.root(filename, "CMakeLists.txt") or config_root

      -- Use global configuration if no local .clang-tidy exists.
      if not config_root then
        table.insert(linter.args, "--config-file=" .. vim.fn.stdpath("config") .. "/.clang-tidy")
      end

      -- Detect the compilation database.
      if root then
        if vim.uv.fs_stat(root .. "/compile_commands.json") then
          table.insert(linter.args, "-p=" .. root)
        elseif vim.uv.fs_stat(root .. "/build/compile_commands.json") then
          table.insert(linter.args, "-p=" .. root .. "/build")
        end
      end

      return linter
    end

    -- Auto-run linters on save
    vim.api.nvim_create_autocmd({ "BufWritePost" }, {
      callback = function()
        lint.try_lint()
      end,
    })
  end,
}
