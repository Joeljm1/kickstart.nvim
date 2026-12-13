vim.cmd("packadd nvim.undotree")
vim.keymap.set("n", "<leader>u", require("undotree").open)

vim.api.nvim_create_autocmd({ "BufRead", "BufNewFile" }, {
  pattern = "*.v3",
  command = "set filetype=scala",
})

-- clear multcursor
vim.api.nvim_create_user_command("ClearMulticursor", function()
  local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end, { desc = "Clear multicursors in the current buffer" })

--- Below is code to chose quicklist or loclist when traversing with alt+j/k
--- it is based on which one was last opened

---@alias ActiveList "qf" | "loc"

---@type ActiveList
local active_list = "qf"
local qf_group = vim.api.nvim_create_augroup("ActiveQfLocList", { clear = true })

-- Track whether the last focused list window was a loclist or quickfix
vim.api.nvim_create_autocmd({ "FileType", "BufWinEnter", "WinEnter" }, {
  group = qf_group,
  callback = function()
    if vim.bo.filetype ~= "qf" then
      return
    end
    local info = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1]
    active_list = (info and info.loclist == 1) and "loc" or "qf"
  end,
})

-- Also track lists populated via :l* / :c* commands even if their window isn't opened
vim.api.nvim_create_autocmd("QuickFixCmdPost", {
  group = qf_group,
  callback = function(ev)
    active_list = (ev.match:sub(1, 1) == "l") and "loc" or "qf"
  end,
})

---@param dir "next" | "prev"
local function jump_list(dir)
  local loc_open = vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
  local qf_open = vim.fn.getqflist({ winid = 0 }).winid ~= 0

  local target = active_list
  if loc_open and not qf_open then
    target = "loc"
  elseif qf_open and not loc_open then
    target = "qf"
  end

  local loc_size = vim.fn.getloclist(0, { size = 0 }).size
  local qf_size = vim.fn.getqflist({ size = 0 }).size

  if target == "loc" and loc_size == 0 and qf_size > 0 then
    target = "qf"
  elseif target == "qf" and qf_size == 0 and loc_size > 0 then
    target = "loc"
  end

  local prefix = target == "loc" and "l" or "c"
  local ok = pcall(vim.cmd, prefix .. dir)
  if not ok then
    local wrap = (dir == "next") and "first" or "last"
    ok = pcall(vim.cmd, prefix .. wrap)
  end
  if ok then
    vim.cmd("normal! zz")
  end
end

vim.keymap.set("n", "<A-j>", function()
  jump_list("next")
end, { desc = "Next in active qf/loclist" })
vim.keymap.set("n", "<A-k>", function()
  jump_list("prev")
end, { desc = "Prev in active qf/loclist" })
