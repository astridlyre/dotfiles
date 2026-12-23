-- [nfnl] lua/moonlight/copilot.fnl
local vim = _G.vim
local sensitive = require("moonlight.sensitive")
local copilot_enabled = false
local function enabled()
  return copilot_enabled
end
local function allowed(bufnr)
  local bufnr0 = (bufnr or vim.api.nvim_get_current_buf())
  local bo = vim.bo[bufnr0]
  return (copilot_enabled and bo.buflisted and (bo.buftype == "") and not sensitive["sensitive?"](vim.api.nvim_buf_get_name(bufnr0)))
end
local function message_for(state)
  if not state then
    return "disabled"
  elseif allowed() then
    return "enabled"
  else
    return "enabled, but not for this file"
  end
end
local function toggle_copilot()
  copilot_enabled = not copilot_enabled
  if copilot_enabled then
    vim.cmd("Copilot enable")
  else
    vim.cmd("Copilot disable")
  end
  print(("Copilot " .. message_for(copilot_enabled)))
  return copilot_enabled
end
return {enabled = enabled, allowed = allowed, ["toggle-copilot"] = toggle_copilot}
