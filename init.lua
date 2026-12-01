vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.undofile = true
vim.opt.splitbelow = true
vim.opt.splitright = true
vim.g.mapleader = " "
vim.opt.timeout = false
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

require("quickfix")

vim.keymap.set("n", "<leader>?", function()
  local output = vim.api.nvim_exec2("nmap", { output = true }).output
  local buf = vim.api.nvim_create_buf(false, true)
  vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(output, "\n", { trimempty = true }))
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].modifiable = false
  for _, key in ipairs({ "q", "<Esc>" }) do
    vim.keymap.set("n", key, "<cmd>close<cr>", { buffer = buf, desc = "Close mappings list" })
  end
  vim.api.nvim_open_win(buf, true, { split = "below", win = -1 })
end, { desc = "Show Normal-mode mappings" })

-- system clipboard: opt-in, so d/c/x don't clobber it
vim.keymap.set({ "n", "v" }, "<leader>y", '"+y',  { desc = "Yank to clipboard" })
vim.keymap.set("n",          "<leader>Y", '"+y$', { desc = "Yank to EOL to clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>p", '"+p',  { desc = "Paste from clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>P", '"+P',  { desc = "Paste before from clipboard" })

-- delete without touching any register
vim.keymap.set({ "n", "v" }, "<leader>d", '"_d',  { desc = "Delete (blackhole)" })

-- paste over a visual selection without losing what you copied
vim.keymap.set("v", "<leader>P", '"_dP',          { desc = "Paste over, keep register" })
