-- [nfnl] minimal.fnl
local vim = _G.vim
for _, name in ipairs({"netrw", "netrwPlugin", "gzip", "zipPlugin", "tarPlugin", "tutor_mode_plugin", "2html_plugin", "remote_plugins"}) do
  vim.g[("loaded_" .. name)] = 1
end
for _, provider in ipairs({"python3", "ruby", "perl", "node"}) do
  vim.g[("loaded_" .. provider .. "_provider")] = 0
end
require("moonlight.options")
for _, key in ipairs({"<leader>u", "<leader>ct", "<leader>ft"}) do
  pcall(vim.keymap.del, "n", key)
end
vim.o.laststatus = 0
vim.o.showmode = true
vim.o.ruler = true
vim.o.signcolumn = "no"
vim.o.undofile = false
vim.o.swapfile = false
vim.o.exrc = false
if vim.g.nvsql then
  vim.g.sql_type_default = "mysql"
  vim.o.autocomplete = true
  vim.o.complete = "o"
  vim.o.completeopt = "menuone,noinsert"
  local function _1_()
    if (vim.fn.pumvisible() == 1) then
      return "<c-x><c-z><cr>"
    else
      return "<cr>"
    end
  end
  vim.keymap.set("i", "<cr>", _1_, {expr = true})
  vim.o.ruler = false
  vim.o.showcmd = false
  vim.o.fillchars = "eob: "
  vim.o.synmaxcol = 1000
else
end
local fallback = {Normal = {fg = "#1a1918", bg = "#faf2eb"}, NormalFloat = {fg = "#1a1918", bg = "#e6e4df"}, Visual = {bg = "#d4d4fa"}, Search = {fg = "#1a1918", bg = "#faebc8"}, IncSearch = {fg = "#1a1918", bg = "#d4d4fa"}, CurSearch = {fg = "#1a1918", bg = "#d4d4fa", bold = true}, CursorLine = {bg = "#f3ebe4"}, Comment = {fg = "#807e79", italic = true}, NonText = {fg = "#b3b1ad"}, Whitespace = {fg = "#b3b1ad"}, Title = {fg = "#1a1918", bold = true}, Constant = {fg = "#1a1918"}, String = {fg = "#1a1918", bg = "#efede6"}, Identifier = {fg = "#1a1918"}, Function = {fg = "#1a1918", bold = true}, Statement = {fg = "#1a1918"}, Type = {fg = "#1a1918"}, Special = {fg = "#1a1918"}, PreProc = {fg = "#1a1918"}, Underlined = {fg = "#0000a6", underline = true}, Directory = {fg = "#0000a6"}, Added = {fg = "#006000"}, Changed = {fg = "#694e00"}, Removed = {fg = "#aa0000"}, ErrorMsg = {fg = "#aa0000"}, WarningMsg = {fg = "#694e00"}, ModeMsg = {fg = "#595855"}, MatchParen = {bg = "#d4d4fa", bold = true}, SpellBad = {undercurl = true, sp = "#aa0000"}, Pmenu = {fg = "#1a1918", bg = "#e6e4df"}, PmenuSel = {fg = "#1a1918", bg = "#d4d4fa"}}
vim.opt.rtp:append(vim.fn.expand("~/projects/deepwhite.nvim"))
if not pcall(vim.cmd.colorscheme, "deepwhite") then
  vim.cmd.highlight("clear")
  for group, colours in pairs(fallback) do
    vim.api.nvim_set_hl(0, group, colours)
  end
else
end
local group = vim.api.nvim_create_augroup("moonlight_minimal", {clear = true})
local function _5_()
  vim.wo.wrap = true
  vim.wo.linebreak = true
  vim.wo.spell = true
  if (vim.bo.filetype == "markdown") then
    vim.bo.textwidth = 0
    return nil
  else
    return nil
  end
end
vim.api.nvim_create_autocmd("FileType", {group = group, pattern = {"gitcommit", "markdown", "mail"}, callback = _5_})
local function _7_()
  return vim.hl.hl_op({higroup = "Visual", timeout = 200})
end
return vim.api.nvim_create_autocmd("TextYankPost", {group = group, callback = _7_})
