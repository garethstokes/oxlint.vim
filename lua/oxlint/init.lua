local M = {}

-- Find oxlint binary in node_modules
local function find_oxlint()
  local root = vim.fn.finddir("node_modules", ".;")
  if root ~= "" then
    local oxlint_bin = vim.fn.fnamemodify(root, ":h") .. "/node_modules/.bin/oxlint"
    if vim.fn.executable(oxlint_bin) == 1 then
      return oxlint_bin
    end
  end
  -- Fall back to global oxlint
  if vim.fn.executable("oxlint") == 1 then
    return "oxlint"
  end
  return nil
end

-- Run oxlint and populate quickfix
function M.run_oxlint()
  local oxlint = find_oxlint()
  if not oxlint then
    vim.notify("Oxlint not found in node_modules/.bin/ or PATH", vim.log.levels.ERROR)
    return
  end

  -- Save all buffers
  vim.cmd("wall")

  -- Run oxlint via makeprg
  local saved_makeprg = vim.o.makeprg
  local saved_errorformat = vim.o.errorformat

  vim.o.makeprg = oxlint .. " --format=unix ."
  vim.o.errorformat = "%f:%l:%c: %m"

  vim.cmd("make!")

  -- Restore settings
  vim.o.makeprg = saved_makeprg
  vim.o.errorformat = saved_errorformat

  -- Open Trouble quickfix if errors exist
  vim.defer_fn(function()
    local qflist = vim.fn.getqflist()
    if #qflist > 0 then
      -- Check if Trouble is available
      local ok, _ = pcall(require, "trouble")
      if ok then
        vim.cmd("Trouble qflist open")
      else
        vim.cmd("copen")
      end
    else
      vim.notify("Oxlint: No errors found!", vim.log.levels.INFO)
    end
  end, 100)
end

-- Setup LSP configuration
function M.setup_lsp()
  local lspconfig = require("lspconfig")
  local configs = require("lspconfig.configs")
  local util = require("lspconfig.util")

  -- Register oxlint LSP if it doesn't exist
  if not configs.oxlint then
    configs.oxlint = {
      default_config = {
        cmd = { "oxc_language_server" },
        filetypes = {
          "javascript",
          "javascriptreact",
          "typescript",
          "typescriptreact",
          "vue",
          "svelte",
        },
        root_dir = function(fname)
          -- First try to find config in ./config/ subdirectory
          local root = util.root_pattern("config/.oxlintrc.json")(fname)
          if root then
            return root
          end
          -- Fall back to standard locations
          return util.root_pattern(".oxlintrc.json", "package.json", ".git")(fname)
        end,
        single_file_support = true,
        settings = {},
      },
    }
  end

  -- Configure to use project-local binary first
  local opts = {}
  opts.on_new_config = function(new_config, root_dir)
    local local_binary = root_dir .. "/node_modules/.bin/oxc_language_server"
    if vim.fn.executable(local_binary) == 1 then
      new_config.cmd = { local_binary }
    end
  end

  lspconfig.oxlint.setup(opts)
end

-- Setup function called by lazy.nvim
function M.setup()
  -- Create user command
  vim.api.nvim_create_user_command("Oxlint", M.run_oxlint, {
    desc = "Run oxlint on entire codebase",
  })

  -- Setup keymaps
  vim.keymap.set("n", "<leader>ox", M.run_oxlint, {
    desc = "Run oxlint on codebase",
  })

  -- Configure makeprg for JS/TS files
  vim.api.nvim_create_autocmd("FileType", {
    pattern = { "javascript", "javascriptreact", "typescript", "typescriptreact" },
    callback = function()
      local oxlint = find_oxlint()
      if oxlint then
        vim.bo.makeprg = oxlint .. " --format=unix"
        vim.bo.errorformat = "%f:%l:%c: %m"
      end
    end,
  })
end

return M
