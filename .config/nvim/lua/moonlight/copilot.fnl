(local vim _G.vim)
(local sensitive (require :moonlight.sensitive))

;; Off until it is turned on, in every new Neovim
(var copilot-enabled false)

(fn enabled []
  "Returns whether Copilot is enabled"
  copilot-enabled)

(fn allowed [bufnr]
  "Whether Copilot may see a buffer: it is on, and this is an ordinary, harmless file"
  (let [bufnr (or bufnr (vim.api.nvim_get_current_buf))
        bo (. vim.bo bufnr)]
    (and copilot-enabled bo.buflisted (= bo.buftype "")
         (not (sensitive.sensitive? (vim.api.nvim_buf_get_name bufnr))))))

(fn message-for [state]
  (if (not state) :disabled
      (allowed) :enabled
      "enabled, but not for this file"))

(fn toggle-copilot []
  "Toggles Copilot on and off, printing a message to indicate the new state"
  (set copilot-enabled (not copilot-enabled))
  (if copilot-enabled (vim.cmd "Copilot enable") (vim.cmd "Copilot disable"))
  (print (.. "Copilot " (message-for copilot-enabled)))
  copilot-enabled)

{: enabled : allowed : toggle-copilot}
