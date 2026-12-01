-- vim.api.nvim_open_win;

-- ChangeTheme = function()
--   local height = vim.api.nvim_win_get_height(0)
--   local width = vim.api.nvim_win_get_width(0)
--   local buf = vim.api.nvim_create_buf(false, true)
--
--   vim.api.nvim_buf_set_lines(buf, 0, -1, false, Options)
--   vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
--   -- vim.api.nvim_set_option_value('readonly', true, { buf = buf })
--
--   local win = vim.api.nvim_open_win(buf, true, {
--     relative = "win",
--     row = math.floor(height / 3),
--     col = math.floor(width / 3),
--     width = math.floor(width / 3),
--     height = math.floor(height / 3),
--     border = "single",
--     anchor = "NW",
--     style = "minimal",
--   })
--
--   vim.keymap.set("n", "<CR>", function()
--     -- 1. Get the line text under the cursor
--     local choice = vim.api.nvim_get_current_line()
--
--     -- 2. Close the window
--     vim.api.nvim_win_close(win, true)
--
--     -- 3. Do something with the choice
--     print("You selected: " .. choice)
--     LoadTheme(choice)
--   end, { buffer = buf, noremap = true, silent = true })
--
--   -- vim.keymap.set('n', 'w', function()
--   --   -- 1. Get the line text under the cursor
--   --   local choice = vim.api.nvim_get_current_line()
--   --
--   --   table.insert(options, 'Hello')
--   --   vim.api.nvim_set_option_value('modifiable', true, { buf = buf })
--   --   vim.api.nvim_buf_set_lines(buf, 0, -1, false, options)
--   --   vim.api.nvim_set_option_value('modifiable', false, { buf = buf })
--   -- end, { buffer = buf, noremap = true, silent = true })
--
--   -- Extra: Map 'q' or 'Esc' to close the menu without choosing
--   local close_keys = { "q", "<Esc>" }
--   for _, key in ipairs(close_keys) do
--     vim.keymap.set("n", key, "<cmd>close<CR>", { buffer = buf, silent = true })
--   end
--   vim.api.nvim_set_option_value("cursorline", true, { win = win })
--
--   -- vim.api.nvim_set_option_value('winhl', 'Normal:MyHighlight', { win = win })
--   vim.api.nvim_create_autocmd("VimResized", {
--     callback = function()
--       if win and vim.api.nvim_win_is_valid(win) then
--         vim.api.nvim_win_set_config(win, {
--           relative = "editor",
--           row = math.floor(vim.o.lines / 3),
--           col = math.floor(vim.o.columns / 3),
--           width = math.floor(vim.o.columns / 3),
--           height = math.floor(vim.o.lines / 3),
--         })
--       end
--     end,
--   })
-- end

ChangeTheme = function()
  local total_w = vim.o.columns
  local total_h = vim.o.lines

  local width = math.floor(total_w * 0.4)
  local height = 10
  local start_row = math.floor((total_h - height) / 2)
  local start_col = math.floor((total_w - width) / 2)

  -- =========================
  -- 1. Create Results Buffer & Window (Bottom)
  -- =========================
  local res_buf = vim.api.nvim_create_buf(false, true)
  local filtered_options = vim.deepcopy(Options)
  vim.api.nvim_buf_set_lines(res_buf, 0, -1, false, filtered_options)
  vim.api.nvim_set_option_value("modifiable", false, { buf = res_buf })

  local res_win = vim.api.nvim_open_win(res_buf, false, {
    relative = "editor",
    row = start_row + 3,
    col = start_col,
    width = width,
    height = height,
    border = "rounded",
    style = "minimal",
  })
  vim.api.nvim_set_option_value("cursorline", true, { win = res_win })

  -- =========================
  -- 2. Create Prompt Buffer & Window (Top Search Bar)
  -- =========================
  local prompt_buf = vim.api.nvim_create_buf(false, true)
  local prompt_win = vim.api.nvim_open_win(prompt_buf, true, {
    relative = "editor",
    row = start_row,
    col = start_col,
    width = width,
    height = 1,
    border = "rounded",
    title = " Search Theme ",
    title_pos = "center",
    style = "minimal",
  })

  -- Start in insert mode inside search bar
  vim.cmd("startinsert!")
  -- =========================
  -- Window Resize Handler
  -- =========================
  local resize_autocmd = vim.api.nvim_create_autocmd("VimResized", {
    callback = function()
      local new_total_w = vim.o.columns
      local new_total_h = vim.o.lines
      local new_w = math.floor(new_total_w * 0.4)
      local new_start_row = math.floor((new_total_h - height) / 2)
      local new_start_col = math.floor((new_total_w - new_w) / 2)

      if prompt_win and vim.api.nvim_win_is_valid(prompt_win) then
        vim.api.nvim_win_set_config(prompt_win, {
          relative = "editor",
          row = new_start_row,
          col = new_start_col,
          width = new_w,
          height = 1,
        })
      end

      if res_win and vim.api.nvim_win_is_valid(res_win) then
        vim.api.nvim_win_set_config(res_win, {
          relative = "editor",
          row = new_start_row + 3,
          col = new_start_col,
          width = new_w,
          height = height,
        })
      end
    end,
  })

  -- Helper to close both windows safely
  local function close_all()
    vim.cmd("stopinsert")
    pcall(vim.api.nvim_del_autocmd, resize_autocmd)
    if vim.api.nvim_win_is_valid(prompt_win) then
      vim.api.nvim_win_close(prompt_win, true)
    end
    if vim.api.nvim_win_is_valid(res_win) then
      vim.api.nvim_win_close(res_win, true)
    end
  end

  -- Cursor mover helper
  local function move_cursor(delta)
    if #filtered_options == 0 then
      return
    end
    local cursor = vim.api.nvim_win_get_cursor(res_win)
    local new_line = math.max(1, math.min(#filtered_options, cursor[1] + delta))
    vim.api.nvim_win_set_cursor(res_win, { new_line, 0 })
  end

  -- Select current item helper
  local function select_current()
    if #filtered_options == 0 then
      close_all()
      return
    end

    local cursor = vim.api.nvim_win_get_cursor(res_win)
    local choice = filtered_options[cursor[1]]
    close_all()

    if choice then
      print("You selected: " .. choice)
      LoadTheme(choice)
    end
  end

  -- =========================
  -- 3. Live Filtering on Type
  -- =========================
  vim.api.nvim_buf_attach(prompt_buf, false, {
    on_lines = function()
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(prompt_buf) or not vim.api.nvim_buf_is_valid(res_buf) then
          return
        end

        local query = vim.api.nvim_buf_get_lines(prompt_buf, 0, 1, false)[1] or ""
        query = query:lower()

        filtered_options = {}
        for _, opt in ipairs(Options) do
          if opt:lower():find(query, 1, true) then
            table.insert(filtered_options, opt)
          end
        end

        vim.api.nvim_set_option_value("modifiable", true, { buf = res_buf })
        vim.api.nvim_buf_set_lines(res_buf, 0, -1, false, filtered_options)
        vim.api.nvim_set_option_value("modifiable", false, { buf = res_buf })

        if #filtered_options > 0 and vim.api.nvim_win_is_valid(res_win) then
          vim.api.nvim_win_set_cursor(res_win, { 1, 0 })
        end
      end)
    end,
  })
  -- =========================
  -- 4. Keymaps for Prompt Buffer
  -- =========================
  local function map_prompt(mode, lhs, rhs)
    vim.keymap.set(mode, lhs, rhs, { buffer = prompt_buf, silent = true, noremap = true })
  end

  -- Move list while in Insert mode
  map_prompt("i", "<C-j>", function()
    move_cursor(1)
  end)
  map_prompt("i", "<C-k>", function()
    move_cursor(-1)
  end)
  map_prompt("i", "<Down>", function()
    move_cursor(1)
  end)
  map_prompt("i", "<Up>", function()
    move_cursor(-1)
  end)

  -- Move list while in Normal mode (j / k / arrows)
  map_prompt("n", "j", function()
    move_cursor(1)
  end)
  map_prompt("n", "k", function()
    move_cursor(-1)
  end)
  map_prompt("n", "<Down>", function()
    move_cursor(1)
  end)
  map_prompt("n", "<Up>", function()
    move_cursor(-1)
  end)

  -- Press 'i' or 'a' in Normal mode to resume typing
  map_prompt("n", "i", "<cmd>startinsert!<CR>")
  map_prompt("n", "a", "<cmd>startinsert!<CR>")

  -- Press <Tab> to toggle focus into the results window directly
  map_prompt("n", "<Tab>", function()
    if vim.api.nvim_win_is_valid(res_win) then
      vim.api.nvim_set_current_win(res_win)
    end
  end)

  -- Select
  map_prompt({ "i", "n" }, "<CR>", select_current)

  -- Quit from Prompt
  map_prompt("n", "q", close_all)
  map_prompt("n", "<Esc>", close_all)
  map_prompt("i", "<C-c>", close_all)

  -- =========================
  -- 5. Keymaps for Results Buffer (if focused)
  -- =========================
  local function map_res(mode, lhs, rhs)
    vim.keymap.set(mode, lhs, rhs, { buffer = res_buf, silent = true, noremap = true })
  end

  map_res("n", "j", function()
    move_cursor(1)
  end)
  map_res("n", "k", function()
    move_cursor(-1)
  end)
  map_res("n", "<CR>", select_current)
  map_res("n", "q", close_all)
  map_res("n", "<Esc>", close_all)
  -- Jump back up to search bar
  map_res("n", "i", function()
    if vim.api.nvim_win_is_valid(prompt_win) then
      vim.api.nvim_set_current_win(prompt_win)
      vim.cmd("startinsert!")
    end
  end)
end

vim.keymap.set("n", "<leader>tt", ChangeTheme, { desc = "Change theme" })

---@class buffWin
---@field buf integer|nil
---@field win integer|nil

---@type buffWin
local run_term = {
  buf = nil,
  win = nil,
}

---@param buffWin buffWin
local deleteBufWin = function(buffWin)
  return function() --TODO: may be reuse the buffer instead??????
    vim.schedule(function()
      if buffWin.win and vim.api.nvim_win_is_valid(buffWin.win) then
        vim.api.nvim_win_close(buffWin.win, true)
      end
      if buffWin.buf and vim.api.nvim_buf_is_valid(buffWin.buf) then
        vim.api.nvim_buf_delete(buffWin.buf, { force = true })
      end
      buffWin.buf = nil
      buffWin.win = nil
      -- buffWin.job = nil
    end)
  end
end

Run = function()
  if run_term.buf ~= nil and vim.api.nvim_buf_is_loaded(run_term.buf) then
    local wins = vim.fn.win_findbuf(run_term.buf)
    if #wins == 0 then
      print("buffer was hidden")
      vim.cmd("vsplit")
      vim.api.nvim_set_current_buf(run_term.buf)
      run_term.buf = vim.api.nvim_get_current_buf()
      run_term.win = vim.api.nvim_get_current_win()
      return
    end
    vim.api.nvim_win_hide(run_term.win)
    -- vim.api.nvim_set_current_buf(run_term.buf)
    return
  end

  local filename = vim.api.nvim_buf_get_name(0)
  -- Create a vertical split
  local ft = vim.bo.filetype
  vim.cmd("vnew")
  run_term.buf = vim.api.nvim_get_current_buf()
  run_term.win = vim.api.nvim_get_current_win()

  -- Launch the terminal in the current (new) window
  if ft == "python" then
    print(string.format("python %s", filename))
    vim.fn.jobstart({ "python", filename }, {
      term = true,

      on_exit = function()
        deleteBufWin(run_term)
      end,
    })
  else
    vim.fn.jobstart("make", {
      term = true,
      on_exit = function()
        deleteBufWin(run_term)
      end,
    })
  end
  -- Optional: Auto-scroll to the bottom as it runs
  vim.cmd("startinsert")
  vim.cmd("stopinsert")
end
vim.keymap.set("n", "<leader>rr", Run, { desc = "Run" })

---@type buffWin
local run_custom_term = {
  buf = nil,
  win = nil,
}

local custom_percentage = 0.4 --40%

---@param cmd string|nil
RunCustom = function(cmd)
  -- check if already window exists
  if run_custom_term.buf ~= nil and vim.api.nvim_buf_is_loaded(run_custom_term.buf) then
    local wins = vim.fn.win_findbuf(run_custom_term.buf)

    -- buffer is hidden
    if #wins == 0 then
      vim.cmd("vsplit")
      vim.cmd("vertical resize " .. math.floor(vim.o.columns * custom_percentage))
      vim.api.nvim_set_current_buf(run_custom_term.buf)
      -- run_custom_term.buf = vim.api.nvim_get_current_buf()
      run_custom_term.win = vim.api.nvim_get_current_win()
      vim.cmd("startinsert")
      return
    end

    -- hide buffer
    vim.api.nvim_win_hide(run_custom_term.win)
    return
  end

  if cmd == nil then
    cmd = vim.fn.input("Enter what to run: ")
  end

  -- Create a vertical split
  vim.cmd("vnew")
  vim.cmd("vertical resize " .. math.floor(vim.o.columns * custom_percentage))
  run_custom_term.buf = vim.api.nvim_get_current_buf()
  run_custom_term.win = vim.api.nvim_get_current_win()

  -- Launch the terminal in the current (new) window
  vim.fn.jobstart(cmd, {
    term = true,
    on_exit = function()
      deleteBufWin(run_custom_term)
    end,
  })
  -- Optional: Auto-scroll to the bottom as it runs
  vim.cmd("startinsert")
end

function RunShell()
  RunCustom("fish")
end
vim.keymap.set({ "n", "i", "t" }, "<C-\\>", RunShell, { desc = "Run shell (fish)" })
vim.keymap.set("n", "<leader>rc", RunCustom, { desc = "Run Custom" })

function ReadDir()
  local uv = vim.uv or vim.loop
  uv.fs_opendir("/home/joeljm/mine", function(err, dir)
    if err then
      print("error opening file ")
      return
    end
    local readDirs
    ---@param tb uv.fs_readdir.entry[][]
    readDirs = function(tb)
      uv.fs_readdir(dir, function(err, entries)
        if err then
          print("error opening file :", err)
          uv.fs_closedir(dir)
          return
        elseif entries then
          tb[#tb + 1] = entries
          readDirs(tb)
        else
          vim.schedule(function()
            print(vim.inspect(tb))
          end)
          uv.fs_closedir(dir, function(close_err)
            if close_err then
              print("error opening file ", close_err)
              uv.fs_closedir(dir)
            end
          end)
        end
      end)
    end
    local tb = {}
    readDirs(tb)
  end)
end

SessManage = function()
  local options = { "Minimal", "Tokyo-night" }

  local height = vim.api.nvim_win_get_height(0)
  local width = vim.api.nvim_win_get_width(0)
  local buf = vim.api.nvim_create_buf(false, true)

  vim.api.nvim_buf_set_lines(buf, 0, -1, false, options)
  vim.api.nvim_set_option_value("modifiable", false, { buf = buf })
  -- vim.api.nvim_set_option_value('readonly', true, { buf = buf })

  local win = vim.api.nvim_open_win(buf, true, {
    relative = "win",
    row = math.floor(height / 3),
    col = math.floor(width / 3),
    width = math.floor(width / 3),
    height = math.floor(height / 3),
    border = "single",
    anchor = "NW",
    style = "minimal",
  })

  vim.keymap.set("n", "<CR>", function()
    local choice = vim.api.nvim_get_current_line()
    vim.api.nvim_win_close(win, true)
    vim.cmd(string.format("source %s", choice))

    if choice == "Option A" then
      -- Trigger specific logic for A
    end
  end, { buffer = buf, noremap = true, silent = true })

  -- vim.keymap.set('n', 'w', function()
  --   -- 1. Get the line text under the cursor
  --   local choice = vim.api.nvim_get_current_line()
  --
  --   table.insert(options, 'Hello')
  --   vim.api.nvim_set_option_value('modifiable', true, { buf = buf })
  --   vim.api.nvim_buf_set_lines(buf, 0, -1, false, options)
  --   vim.api.nvim_set_option_value('modifiable', false, { buf = buf })
  -- end, { buffer = buf, noremap = true, silent = true })

  -- Extra: Map 'q' or 'Esc' to close the menu without choosing
  local close_keys = { "q", "<Esc>" }
  for _, key in ipairs(close_keys) do
    vim.keymap.set("n", key, "<cmd>close<CR>", { buffer = buf, silent = true })
  end
  vim.api.nvim_set_option_value("cursorline", true, { win = win })

  -- vim.api.nvim_set_option_value('winhl', 'Normal:MyHighlight', { win = win })
  vim.api.nvim_create_autocmd("VimResized", {
    callback = function()
      if win and vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_set_config(win, {
          relative = "editor",
          row = math.floor(vim.o.lines / 3),
          col = math.floor(vim.o.columns / 3),
          width = math.floor(vim.o.columns / 3),
          height = math.floor(vim.o.lines / 3),
        })
      end
    end,
  })
end

Test2 = function()
  vim.ui.input({ prompt = "this is a test " }, function(inp)
    print(inp)
  end)
end
