# oxlint.vim

A Neovim plugin for [oxlint](https://oxc.rs/) integration, providing both LSP support and whole-codebase linting with [Trouble.nvim](https://github.com/folke/trouble.nvim) integration.

## Features

- 🚀 **LSP Integration**: Automatic oxlint language server setup for real-time diagnostics
- 📋 **Whole Codebase Linting**: Run oxlint across your entire project with one command
- 🔍 **Trouble.nvim Integration**: Automatically display lint results in Trouble's enhanced quickfix view
- 📦 **Project-local Binary Detection**: Automatically uses `node_modules/.bin/oxlint` and `node_modules/.bin/oxc_language_server`
- ⚡ **Lazy Loading**: Only loads for JavaScript/TypeScript filetypes
- 🎯 **Zero Configuration**: Works out of the box with sensible defaults

## Requirements

- Neovim >= 0.9.0
- [oxlint](https://oxc.rs/) installed in your project (`npm install -D oxlint`) or globally
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig)
- [trouble.nvim](https://github.com/folke/trouble.nvim) (optional, for enhanced quickfix display)

## Installation

### With [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
  "garethstokes/oxlint.vim",
  dependencies = {
    "neovim/nvim-lspconfig",
    { "folke/trouble.nvim", optional = true },
  },
  ft = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" },
  keys = {
    { "<leader>ox", desc = "Run oxlint on codebase" },
  },
  config = function()
    require("oxlint").setup()
  end,
}
```

### With [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
  "garethstokes/oxlint.vim",
  requires = {
    "neovim/nvim-lspconfig",
    "folke/trouble.nvim",  -- optional
  },
  ft = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" },
  config = function()
    require("oxlint").setup()
  end,
}
```

### LazyVim Users

If you're using [LazyVim](https://www.lazyvim.org/), add this to your plugins:

```lua
return {
  {
    "garethstokes/oxlint.vim",
    dependencies = {
      "neovim/nvim-lspconfig",
      { "folke/trouble.nvim", optional = true },
    },
    ft = { "javascript", "javascriptreact", "typescript", "typescriptreact", "vue", "svelte" },
    keys = {
      { "<leader>ox", desc = "Run oxlint on codebase" },
    },
    config = function()
      require("oxlint").setup()
    end,
  },

  -- Configure oxlint LSP
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        oxlint = {},
      },
      setup = {
        oxlint = function(_, opts)
          require("oxlint").setup_lsp()
          return true
        end,
      },
    },
  },

  -- Optional: Add which-key descriptions
  {
    "folke/which-key.nvim",
    optional = true,
    opts = {
      spec = {
        { "<leader>o", group = "oxlint", mode = { "n", "v" } },
      },
    },
  },
}
```

## Usage

### Commands

- `:Oxlint` - Run oxlint on entire codebase and display results in Trouble

### Keymaps

Default keymap:
- `<leader>ox` - Run oxlint on codebase

You can customize the keymap in your plugin config:

```lua
{
  "garethstokes/oxlint.vim",
  keys = {
    { "<leader>ol", desc = "Run oxlint on codebase" },  -- Custom keymap
  },
  config = function()
    require("oxlint").setup()
  end,
}
```

### LSP

The oxlint LSP server will automatically attach to JavaScript/TypeScript files when `oxc_language_server` is available in:
- `node_modules/.bin/oxc_language_server` (preferred, project-local)
- Global PATH

The LSP provides real-time diagnostics as you type, while the `:Oxlint` command lints your entire codebase.

## Configuration

The plugin works with zero configuration, but you can customize behavior:

```lua
require("oxlint").setup({
  -- Custom configuration options (currently uses defaults)
})
```

The plugin automatically:
1. Searches for oxlint binaries in `node_modules/.bin/` first, then falls back to PATH
2. Configures `makeprg` and `errorformat` for JavaScript/TypeScript files
3. Saves all buffers before running lint
4. Opens Trouble quickfix if errors are found, otherwise shows a notification

## How It Works

### LSP Integration

When you open a JavaScript/TypeScript file, the plugin:
1. Looks for `oxc_language_server` in your project's `node_modules/.bin/`
2. Falls back to global `oxc_language_server` if not found locally
3. Attaches the LSP to provide real-time diagnostics

### Whole Codebase Linting

When you run `:Oxlint` or press `<leader>ox`:
1. All modified buffers are saved
2. Oxlint runs on your entire project with `--format=unix`
3. Results are parsed into Neovim's quickfix list
4. Trouble.nvim opens automatically if errors are found
5. You can jump to any error with `Enter`

## API

You can also use the plugin's functions directly:

```lua
local oxlint = require("oxlint")

-- Run oxlint on codebase
oxlint.run_oxlint()

-- Setup LSP configuration
oxlint.setup_lsp()

-- Setup plugin (called automatically)
oxlint.setup()
```

## Troubleshooting

### LSP not attaching

1. Check if `oxc_language_server` is installed:
   ```bash
   # For project-local installation (recommended)
   npm install -D oxlint

   # Or globally
   npm install -g oxlint
   ```

2. Verify the binary exists:
   ```bash
   ls node_modules/.bin/oxc_language_server
   ```

3. Check LSP status in Neovim:
   ```vim
   :LspInfo
   ```

### `:Oxlint` command not found

Make sure the plugin is loaded. Since it uses lazy loading with `ft`, open a JavaScript/TypeScript file first, then the command will be available.

## Contributing

Contributions are welcome! Feel free to open issues or submit pull requests.

## License

MIT

## Acknowledgments

- [oxc](https://oxc.rs/) - The fast JavaScript linter
- [Trouble.nvim](https://github.com/folke/trouble.nvim) - Beautiful diagnostics UI
- [nvim-lspconfig](https://github.com/neovim/nvim-lspconfig) - LSP configuration helper
