return {
  { "tpope/vim-sleuth", event = { "BufReadPost", "BufNewFile" } },
  { "numToStr/Comment.nvim", event = "VeryLazy", opts = {} },
  { "windwp/nvim-autopairs", event = "InsertEnter", opts = {} },
}