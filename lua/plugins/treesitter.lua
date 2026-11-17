-- ~/.config/nvim/lua/plugins/treesitter.lua
return {
  "nvim-treesitter/nvim-treesitter",
  build = ":TSUpdate",
  lazy = false,
  config = function()
    local langs = {
      "c", "cpp", "go", "python", "rust", "toml", "make", "cmake", "meson", "asm",
      "lua", "vim", "vimdoc", "bash", "json", "yaml", "markdown",
    }

    require("nvim-treesitter").install(langs)

    vim.api.nvim_create_autocmd("FileType", {
      pattern = langs,
      callback = function()
        pcall(vim.treesitter.start)
      end,
    })
  end,
}
