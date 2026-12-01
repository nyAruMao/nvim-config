return {
  { "tpope/vim-sleuth", event = { "BufReadPost", "BufNewFile" } },
  {
    "numToStr/Comment.nvim",
    event = "VeryLazy",
    init = function()
      if vim.fn.maparg("gcc", "n", false, true).lhs then
        vim.keymap.del("n", "gcc")
      end
    end,
    opts = {
      toggler = { line = "<leader>cc", block = "<leader>cb" },
      extra = { below = "<leader>co", above = "<leader>cO", eol = "<leader>cA" },
    },
  },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}
