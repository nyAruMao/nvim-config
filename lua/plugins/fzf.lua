return {
  "junegunn/fzf.vim",
  dependencies = { "junegunn/fzf" },
  keys = {
    { "<Leader><Leader>", "<Cmd>Files<CR>",   desc = "Find files" },
    { "<Leader>,",        "<Cmd>Buffers<CR>", desc = "Find buffers" },
    { "<Leader>/",        "<Cmd>Rg<CR>",      desc = "Search project" },
  },
}