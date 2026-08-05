vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.undofile = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.g.mapleader = " "
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 0
vim.opt.list = true
vim.opt.listchars = {
  tab = "» ",
  trail = "•",
  nbsp = "␣",
}

local tab_filetypes = { "make", "go", "just", "tsv" }
vim.api.nvim_create_autocmd("FileType", {
  pattern = tab_filetypes,
  command = "setlocal noexpandtab",
})

-- bootstrap lazy
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

vim.opt.termguicolors = true
vim.opt.background = "dark"

require("lazy").setup("plugins")

-- Preview quickfix entries as the cursor moves; Enter selects and closes.
vim.api.nvim_create_autocmd("FileType", {
  pattern = "qf",
  callback = function(ev)
    local qf_win = vim.api.nvim_get_current_win()

    local function jump_to_current(keep_list_open)
      if not vim.api.nvim_win_is_valid(qf_win) then return end

      local entry = vim.api.nvim_win_get_cursor(qf_win)[1]
      local modifier = keep_list_open and "keepjumps " or ""
      vim.cmd(("silent %s%dcc"):format(modifier, entry))

      if keep_list_open and vim.api.nvim_win_is_valid(qf_win) then
        vim.api.nvim_set_current_win(qf_win)
      else
        vim.cmd("cclose")
      end
    end

    vim.api.nvim_create_autocmd("CursorMoved", {
      buffer = ev.buf,
      callback = function() jump_to_current(true) end,
    })

    vim.keymap.set("n", "<CR>", function() jump_to_current(false) end, {
      buffer = ev.buf,
      silent = true,
      desc = "Open quickfix result and close quickfix",
    })
    vim.keymap.set("n", "q", "<cmd>cclose<cr>", {
      buffer = ev.buf,
      silent = true,
      desc = "Close quickfix",
    })
  end,
})

-- system clipboard: opt-in, so d/c/x don't clobber it
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y',  { desc = "Yank to clipboard" })
vim.keymap.set("n",          "<leader>Y", '"+y$', { desc = "Yank to EOL to clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p',  { desc = "Paste from clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>P", '"+P',  { desc = "Paste before from clipboard" })

-- delete without touching any register
vim.keymap.set({ "n", "v" }, "<leader>d", '"_d',  { desc = "Delete (blackhole)" })

-- paste over a visual selection without losing what you copied
vim.keymap.set("v", "<leader>P", '"_dP',          { desc = "Paste over, keep register" })
