local descriptions = {
  ["%"] = "Jump to matching delimiter or keyword",
  ["g%"] = "Cycle backward through matching items",
  ["[%"] = "Jump to previous unmatched group",
  ["]%"] = "Jump to next unmatched group",
  ["a%"] = "Select the surrounding matching group",
}

for _, mode in ipairs({ "n", "x", "o" }) do
  for key, desc in pairs(descriptions) do
    local mapping = vim.fn.maparg(key, mode, false, true)
    if mapping.rhs and vim.startswith(mapping.rhs, "<Plug>(Matchit") then
      local target = vim.fn.maparg(mapping.rhs, mode, false, true)
      for _, map in ipairs({ mapping, target }) do
        if map.lhs and not map.desc then
          map.desc = desc
          vim.fn.mapset(map)
        end
      end

      if mode == "n" and (key == "[%" or key == "]%") then
        local keys = vim.keycode(mapping.rhs)
        vim.keymap.set("n", key, function()
          local origin = vim.fn.winsaveview()
          vim.cmd.normal({ args = { vim.v.count1 .. keys } })
          if vim.fn.line(".") == origin.lnum then return end

          -- Matchit records a line mark. Record the original column as well.
          local destination = vim.fn.winsaveview()
          vim.fn.winrestview(origin)
          vim.cmd("normal! m'")
          vim.fn.winrestview(destination)
        end, { desc = desc, silent = mapping.silent == 1 })
      end
    end
  end
end
