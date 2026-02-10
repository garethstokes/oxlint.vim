-- oxlint.vim - Oxlint integration for Neovim
-- Maintainer: Gareth Stokes
-- License: MIT

if vim.g.loaded_oxlint then
  return
end
vim.g.loaded_oxlint = 1

-- Setup will be called by lazy.nvim or manually by user
-- This file just ensures the plugin is marked as loaded
