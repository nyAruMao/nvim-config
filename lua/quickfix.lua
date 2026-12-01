local api = vim.api
local group = api.nvim_create_augroup("QuickfixPreview", { clear = true })
local highlight = api.nvim_create_namespace("QuickfixPreview")

vim.keymap.set("n", "<C-o>", function()
  local count = vim.v.count1
  local saved = vim.w.quickfix_return
  vim.w.quickfix_return = nil
  if saved and saved.buf == api.nvim_get_current_buf()
    and saved.tick == api.nvim_buf_get_changedtick(saved.buf)
    and vim.deep_equal(saved.jumps, vim.fn.getjumplist()) then
    api.nvim_win_set_cursor(0, saved.cursor)
    count = count - 1
  end
  if count > 0 then
    vim.cmd.normal({ bang = true, args = { count .. vim.keycode("<C-o>") } })
  end
end, { desc = "Go to previous jump" })

api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "qf",
  callback = function(ev)
    local preview, list, file
    local pending = false

    local function close_preview()
      if preview and api.nvim_win_is_valid(preview) then api.nvim_win_close(preview, true) end
      preview = nil
    end

    local function is_loclist(win)
      return vim.fn.getwininfo(win)[1].loclist == 1
    end

    local function update_preview()
      if api.nvim_get_current_buf() ~= ev.buf then return end

      local win = api.nvim_get_current_win()
      local function get_list(what)
        if is_loclist(win) then return vim.fn.getloclist(win, what) end
        return vim.fn.getqflist(what)
      end

      local info = get_list({ id = 0, changedtick = 0 })
      if not list or info.id ~= list.id or info.changedtick ~= list.changedtick then
        list = get_list({ id = 0, changedtick = 0, items = 0 })
      end

      local row = api.nvim_win_get_cursor(win)[1]
      local item = list.items and list.items[row]
      local width = math.min(100, api.nvim_win_get_width(win) - 2)
      local height = math.min(11, api.nvim_win_get_position(win)[1] - 2)
      if not item or item.valid == 0 or item.bufnr == 0 or not api.nvim_buf_is_valid(item.bufnr)
        or item.lnum < 1 or width < 1 or height < 1 then
        close_preview()
        return
      end

      local first = math.max(1, item.lnum - math.floor(height / 2))
      local last = first + height - 1
      local filename = api.nvim_buf_get_name(item.bufnr)
      local lines
      if api.nvim_buf_is_loaded(item.bufnr) then
        lines = api.nvim_buf_get_lines(item.bufnr, first - 1, last, false)
      else
        if not file or file.name ~= filename or last > file.limit then
          -- Read ahead so nearby results reuse the same disk read.
          local limit = last + 64
          local ok, contents = pcall(vim.fn.readfile, filename, "", limit)
          file = ok and { name = filename, limit = #contents < limit and math.huge or limit, lines = contents } or nil
        end
        lines = file and vim.list_slice(file.lines, first, last) or {}
      end

      local line = item.lnum - first + 1
      if not lines[line] then
        close_preview()
        return
      end

      local buf = preview and api.nvim_win_is_valid(preview) and api.nvim_win_get_buf(preview)
      if not buf then
        buf = api.nvim_create_buf(false, true)
        vim.bo[buf].bufhidden = "wipe"
      end
      api.nvim_buf_set_lines(buf, 0, -1, false, lines)
      local syntax = vim.bo[item.bufnr].filetype
      if syntax == "" then syntax = vim.filetype.match({ filename = filename }) or "" end
      if vim.bo[buf].syntax ~= syntax then vim.bo[buf].syntax = syntax end

      api.nvim_buf_clear_namespace(buf, highlight, 0, -1)
      local col = math.max(0, item.col - 1)
      if item.vcol == 0 and item.end_lnum == item.lnum and item.end_col > item.col and col < #lines[line] then
        api.nvim_buf_set_extmark(buf, highlight, line - 1, col, {
          end_col = math.min(item.end_col - 1, #lines[line]),
          hl_group = "Search",
        })
      end

      local config = {
        relative = "win", win = win, anchor = "SW", row = 0, col = 0,
        width = width, height = #lines, border = "rounded", focusable = false,
        title = (" %s:%d "):format(vim.fn.fnamemodify(filename, ":t"), item.lnum),
      }
      if preview and api.nvim_win_is_valid(preview) then
        api.nvim_win_set_config(preview, config)
      else
        config.style = "minimal"
        preview = api.nvim_open_win(buf, false, config)
        vim.wo[preview].cursorline = true
        vim.wo[preview].wrap = false
      end
      api.nvim_win_set_cursor(preview, { line, math.min(col, #lines[line]) })
    end

    local function schedule_preview()
      if pending then return end
      pending = true
      vim.schedule(function()
        pending = false
        update_preview()
      end)
    end

    api.nvim_create_autocmd({ "WinEnter", "BufEnter", "CursorMoved", "VimResized" }, {
      group = group,
      buffer = ev.buf,
      callback = schedule_preview,
    })
    api.nvim_create_autocmd("WinLeave", {
      group = group,
      buffer = ev.buf,
      callback = function()
        close_preview()
        list, file = nil, nil
      end,
    })

    vim.keymap.set("n", "<CR>", function()
      local loclist = is_loclist(api.nvim_get_current_win())
      local origins = {}
      for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
        origins[win] = { buf = api.nvim_win_get_buf(win), cursor = api.nvim_win_get_cursor(win) }
      end
      vim.cmd(("%d%s"):format(vim.fn.line("."), loclist and "ll" or "cc"))
      vim.cmd(loclist and "lclose" or "cclose")

      -- The native jumplist skips jumps within the same line.
      local origin = origins[api.nvim_get_current_win()]
      local cursor = api.nvim_win_get_cursor(0)
      vim.w.quickfix_return = nil
      if origin and origin.buf == api.nvim_get_current_buf()
        and origin.cursor[1] == cursor[1] and origin.cursor[2] ~= cursor[2] then
        origin.tick = api.nvim_buf_get_changedtick(origin.buf)
        origin.jumps = vim.fn.getjumplist()
        vim.w.quickfix_return = origin
      end
    end, { buffer = ev.buf, silent = true, desc = "Open result and close list" })
    vim.keymap.set("n", "q", function()
      vim.cmd(is_loclist(api.nvim_get_current_win()) and "lclose" or "cclose")
    end, { buffer = ev.buf, silent = true, desc = "Close result list" })

    schedule_preview()
  end,
})
