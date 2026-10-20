return {
  "hat0uma/csvview.nvim",
  ft = { "csv", "tsv" },
  cmd = { "CsvViewEnable", "CsvViewDisable", "CsvViewToggle", "CsvViewInfo" },
  opts = {
    view = { display_mode = "border" },
    keymaps = {
      textobject_field_inner = { "if", mode = { "o", "x" } },
      textobject_field_outer = { "af", mode = { "o", "x" } },
      jump_next_field_start = { "<Tab>", mode = { "n", "v" } },
      jump_prev_field_start = { "<S-Tab>", mode = { "n", "v" } },
    },
  },
  config = function(_, opts)
    local csvview = require("csvview")
    csvview.setup(opts)

    local function enable(buf)
      if not csvview.is_enabled(buf) then csvview.enable(buf) end
    end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("CsvViewAutoEnable", { clear = true }),
      pattern = { "csv", "tsv" },
      callback = function(ev) enable(ev.buf) end,
    })

    if vim.tbl_contains({ "csv", "tsv" }, vim.bo.filetype) then
      enable(vim.api.nvim_get_current_buf())
    end
  end,
}
