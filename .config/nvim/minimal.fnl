;; A small Neovim for quick edits: prompts, commit messages, single files.
;; My options, keys and colours, but no plugins. Start it with nvim-min.
(local vim _G.vim)

;; Built-in plugins that only cost time here
(each [_ name (ipairs [:netrw
                       :netrwPlugin
                       :gzip
                       :zipPlugin
                       :tarPlugin
                       :tutor_mode_plugin
                       :2html_plugin
                       :remote_plugins])]
  (tset vim.g (.. :loaded_ name) 1))

(each [_ provider (ipairs [:python3 :ruby :perl :node])]
  (tset vim.g (.. :loaded_ provider :_provider) 0))

(require :moonlight.options)

;; Keys for plugins that aren't here
(each [_ key (ipairs [:<leader>u :<leader>ct :<leader>ft])]
  (pcall vim.keymap.del :n key))

(set vim.o.laststatus 0)
(set vim.o.showmode true)
(set vim.o.ruler true)
(set vim.o.signcolumn :no)
;; These files are often private or short-lived
(set vim.o.undofile false)
(set vim.o.swapfile false)
;; Don't run a project's own .nvim.lua
(set vim.o.exrc false)

;; The real colour scheme if it can be found, otherwise its main colours. Claude Code's
;; sandbox, for one, doesn't show ~/projects/deepwhite.nvim.
(local fallback
       {:Normal {:fg "#1a1918" :bg "#faf2eb"}
        :NormalFloat {:fg "#1a1918" :bg "#e6e4df"}
        :Visual {:bg "#d4d4fa"}
        :Search {:fg "#1a1918" :bg "#faebc8"}
        :IncSearch {:fg "#1a1918" :bg "#d4d4fa"}
        :CurSearch {:fg "#1a1918" :bg "#d4d4fa" :bold true}
        :CursorLine {:bg "#f3ebe4"}
        :Comment {:fg "#807e79" :italic true}
        :NonText {:fg "#b3b1ad"}
        :Whitespace {:fg "#b3b1ad"}
        :Title {:fg "#1a1918" :bold true}
        :Constant {:fg "#1a1918"}
        :String {:fg "#1a1918" :bg "#efede6"}
        :Identifier {:fg "#1a1918"}
        :Function {:fg "#1a1918" :bold true}
        :Statement {:fg "#1a1918"}
        :Type {:fg "#1a1918"}
        :Special {:fg "#1a1918"}
        :PreProc {:fg "#1a1918"}
        :Underlined {:fg "#0000a6" :underline true}
        :Directory {:fg "#0000a6"}
        :Added {:fg "#006000"}
        :Changed {:fg "#694e00"}
        :Removed {:fg "#aa0000"}
        :ErrorMsg {:fg "#aa0000"}
        :WarningMsg {:fg "#694e00"}
        :ModeMsg {:fg "#595855"}
        :MatchParen {:bg "#d4d4fa" :bold true}
        :SpellBad {:undercurl true :sp "#aa0000"}
        :Pmenu {:fg "#1a1918" :bg "#e6e4df"}
        :PmenuSel {:fg "#1a1918" :bg "#d4d4fa"}})

(vim.opt.rtp:append (vim.fn.expand "~/projects/deepwhite.nvim"))

(when (not (pcall vim.cmd.colorscheme :deepwhite))
  (vim.cmd.highlight :clear)
  (each [group colours (pairs fallback)]
    (vim.api.nvim_set_hl 0 group colours)))

(local group (vim.api.nvim_create_augroup :moonlight_minimal {:clear true}))

(vim.api.nvim_create_autocmd :FileType
                             {: group
                              :pattern [:gitcommit :markdown :mail]
                              :callback (fn []
                                          (set vim.wo.wrap true)
                                          (set vim.wo.linebreak true)
                                          (set vim.wo.spell true)
                                          ;; Long lines stay long: they get pasted elsewhere
                                          (when (= vim.bo.filetype :markdown)
                                            (set vim.bo.textwidth 0)))})

(vim.api.nvim_create_autocmd :TextYankPost
                             {: group
                              :callback (fn []
                                          (vim.hl.hl_op {:higroup :IncSearch
                                                         :timeout 200}))})
