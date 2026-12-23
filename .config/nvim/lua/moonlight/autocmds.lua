-- [nfnl] lua/moonlight/autocmds.fnl
local vim = _G.vim
local function augroup(name)
  return vim.api.nvim_create_augroup(("moonlight_" .. name), {clear = true})
end
local core = require("nfnl.core")
local function with_augroup(name, cmds, opts)
  return vim.api.nvim_create_autocmd(cmds, core.assoc(opts, {group = augroup(name)}))
end
local function _1_()
  if (vim.bo.filetype == "go") then
    return vim.api.nvim_buf_set_keymap(0, "i", ";;", ":=", {silent = true, desc = "Convert ;; to :="})
  else
    return nil
  end
end
with_augroup("golang", "FileType", {callback = _1_})
local function _3_()
  if (vim.bo.filetype == "qf") then
    vim.bo.buflisted = false
    return nil
  else
    return nil
  end
end
with_augroup("noqfixlisted", "FileType", {callback = _3_})
local function _5_()
  if (not vim.wo.cursorline and (vim.fn.win_gettype() ~= "popup") and not vim.wo.pvw) then
    vim.wo.cursorline = true
    return nil
  else
    return nil
  end
end
with_augroup("cursorline", {"WinEnter", "BufEnter", "InsertLeave"}, {callback = _5_})
local function _7_()
  if vim.wo.cursorline then
    vim.wo.cursorline = false
    return nil
  else
    return nil
  end
end
with_augroup("nocursorline", {"WinLeave", "BufLeave", "InsertEnter"}, {callback = _7_})
local function _9_(event)
  local sensitive = require("moonlight.sensitive")
  return sensitive["protect-buffer"](event.buf)
end
with_augroup("sensitive_files", {"BufReadPre", "BufNewFile", "BufFilePost"}, {callback = _9_})
local function _10_()
  return vim.cmd("tabdo wincmd =")
end
with_augroup("winresize", "VimResized", {callback = _10_})
local function _11_(event)
  core["assoc-in"](vim.bo, {event.buf, "buflisted"}, false)
  return vim.api.nvim_buf_set_keymap(event.buf, "n", "q", "<Cmd>close<CR>", {silent = true, desc = "Close buffer"})
end
with_augroup("close_with_q", "FileType", {pattern = {"copilot", "help", "lspinfo", "nofile", "notify", "PlenaryTestPopup", "prompt", "qf", "query", "spectre_panel", "startuptime", "terminal", "toggleterm", "tsplayground"}, callback = _11_})
local function _12_()
  vim.wo.wrap = true
  vim.wo.spell = true
  return nil
end
with_augroup("wrap_spell", "FileType", {pattern = {"gitcommit", "markdown"}, callback = _12_})
local function _13_()
  return vim.hl.hl_op({higroup = "IncSearch", timeout = 200})
end
with_augroup("hl_op", "TextYankPost", {callback = _13_})
return with_augroup("lilypond", "BufEnter", {command = "syntax sync fromstart", pattern = {"*.ly", "*.ily", "*.tex"}})
