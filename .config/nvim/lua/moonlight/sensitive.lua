-- [nfnl] lua/moonlight/sensitive.fnl
local names = {"^%.env", "%.env$", "%.env%.", "^%.?envrc", "secret", "credential", "passw", "%.pem$", "%.key$", "%.p12$", "%.pfx$", "%.kdbx$", "%.gpg$", "%.asc$", "%.age$", "%.tfvars", "%.tfstate", "%.journal$", "%.ovpn$", "^id_%w+$", "^%.npmrc$", "^%.netrc$", "^%.pgpass$", "^%.pypirc$", "^%.htpasswd$", "^%.git%-credentials$", "^docker%-compose%.override%.ya?ml$", "^kubeconfig", "^u2f_", "^accounts%.conf$", "^hosts%.yml$", "history$"}
local paths = {"/%.ssh/", "/%.gnupg/", "/%.aws/", "/%.kube/", "/%.password%-store/", "/github%-copilot/", "/share/backup/", "/share/gpg%-unlock/", "^/dev/shm/", "^/run/user/"}
local function matches_any_3f(patterns, text)
  local found = false
  for _, pattern in ipairs(patterns) do
    if found then break end
    found = (nil ~= text:find(pattern))
  end
  return found
end
local function sensitive_3f(path)
  local full = vim.fn.fnamemodify(path, ":p"):lower()
  local real = (vim.uv.fs_realpath(path) or path):lower()
  local check
  local function _1_(p)
    return (matches_any_3f(names, vim.fs.basename(p)) or matches_any_3f(paths, p))
  end
  check = _1_
  return ((path ~= "") and (check(full) or check(real)))
end
local function protect_buffer(bufnr)
  if sensitive_3f(vim.api.nvim_buf_get_name(bufnr)) then
    vim.bo[bufnr]["undofile"] = false
    vim.bo[bufnr]["swapfile"] = false
    return nil
  else
    return nil
  end
end
return {["sensitive?"] = sensitive_3f, ["protect-buffer"] = protect_buffer}
