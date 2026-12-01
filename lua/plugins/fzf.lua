return {
  "junegunn/fzf.vim",
  dependencies = { "junegunn/fzf" },
  cmd = "Rg",
  keys = {
    {
      "<Leader><Leader>",
      function()
        local spec = vim.fn["fzf#vim#with_preview"]({
          source = "rg --files --hidden --follow --glob '!.git' --glob '!node_modules'",
        })
        vim.fn["fzf#vim#files"]("", spec)
      end,
      desc = "Find files",
    },
    { "<Leader>,",        "<Cmd>Buffers<CR>", desc = "Find buffers" },
    { "<Leader>/",        "<Cmd>Rg<CR>",      desc = "Search project" },
    { "<Leader>w",        "<Leader>sw",      desc = "Search word under cursor", remap = true },
    {
      "<Leader>sw",
      function()
        local word = vim.fn.expand("<cword>")
        if word == "" then
          vim.notify("No word under cursor", vim.log.levels.INFO)
          return
        end

        local command = "rg --column --line-number --no-heading --color=always --fixed-strings --word-regexp -- "
          .. vim.fn["fzf#shellescape"](word)
        vim.fn["fzf#vim#grep"](command, vim.fn["fzf#vim#with_preview"]())
      end,
      desc = "Search word under cursor",
    },
  },
}
