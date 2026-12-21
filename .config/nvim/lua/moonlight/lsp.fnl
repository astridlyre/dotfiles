(local vim _G.vim)
(local kmap vim.keymap.set)

;; -- Utils --
(fn get-diagnostic-at-cursor []
  "Get the diagnostic message at the current cursor position."
  (let [cur-buf (vim.api.nvim_get_current_buf)
        [line col] (vim.api.nvim_win_get_cursor 0)
        entries (vim.diagnostic.get cur-buf {:lnum (- line 1)})
        res {}]
    (each [_ v (pairs entries)]
      (when (and (<= v.col col) (>= v.end_col col))
        (table.insert res {:code v.code
                           :message v.message
                           :range {:start {:character v.col :line v.lnum}
                                   :end {:character v.end_col :line v.end_lnum}}
                           :severity v.severity
                           :source v.source})))
    res))

(fn lsp-maps [_ bufnr]
  (kmap :n :gD vim.lsp.buf.declaration
        {:buffer bufnr :desc "Go to declaration"})
  (kmap :n :gd vim.lsp.buf.definition {:buffer bufnr :desc "Go to definition"})
  (kmap :n :K vim.lsp.buf.hover {:buffer bufnr :desc "LSP hover"})
  (kmap :n :gi vim.lsp.buf.implementation
        {:buffer bufnr :desc "Go to implementation"})
  (kmap :n :gr vim.lsp.buf.references {:buffer bufnr :desc "Go to references"})
  (kmap :n :<leader>rn vim.lsp.buf.rename {:buffer bufnr :desc "LSP rename"})
  (kmap :n :<leader>qf vim.diagnostic.setqflist
        {:buffer bufnr :desc "Set quickfix from diagnostics"})
  (kmap :n :<leader>ca
        (fn []
          (vim.lsp.buf.code_action {:context {:diagnostics (get-diagnostic-at-cursor)}}))
        {:buffer bufnr :desc "LSP code action"})
  (kmap :n :<leader>ld
        (fn []
          (vim.diagnostic.open_float nil {:source :always :border :rounded}))
        {:buffer bufnr :desc "Show line diagnostics"})
  (kmap :n :<c-j>
        (fn []
          (vim.diagnostic.jump {:count 1
                                :on_jump (fn []
                                           (vim.diagnostic.open_float nil
                                                                      {:border :rounded}))}))
        {:buffer bufnr :desc "Go to next diagnostic"})
  (kmap :n :<c-k>
        (fn []
          (vim.diagnostic.jump {:count -1
                                :on_jump (fn []
                                           (vim.diagnostic.open_float nil
                                                                      {:border :rounded}))}))
        {:buffer bufnr :desc "Go to previous diagnostic"}))

(fn make-caps []
  (let [cmp (require :blink-cmp)]
    (cmp.get_lsp_capabilities (vim.lsp.protocol.make_client_capabilities))))

;; Only TypeScript >= 7 ships the native language server behind `--lsp`; older
;; `tsc` binaries exit 1 on it. Cached since this shells out per binary.
(local tsc-major-cache {})

(fn tsc-major [bin]
  "Major version reported by a tsc-like binary, or 0 if it can't be determined."
  (when (= nil (. tsc-major-cache bin))
    (let [(ok res) (pcall #(: (vim.system [bin :--version] {:text true}) :wait
                              5000))
          major (and ok (= res.code 0)
                     (tonumber (string.match (or res.stdout "") "(%d+)%.")))]
      (tset tsc-major-cache bin (or major 0))))
  (. tsc-major-cache bin))

(fn resolve-tsc [root]
  "Nearest tsc that speaks --lsp, falling back to global tsc"
  (var found nil)
  (each [_ bin (ipairs (if root
                           [(vim.fs.joinpath root :node_modules/.bin/tsc) :tsc]
                           [:tsc])) &until found]
    (when (and (= 1 (vim.fn.executable bin)) (>= (tsc-major bin) 7))
      (set found bin)))
  (or found "~/.npm-global/bin/tsc"))

(fn tsc-cmd [dispatchers config]
  (vim.lsp.rpc.start [(resolve-tsc (?. config :root_dir)) :--lsp :--stdio]
                     dispatchers))

;; LSP Servers Config
(fn clangd []
  "Configure clangd LSP server with specific options."
  (vim.lsp.config :clangd {:cmd [:clangd
                                 :--background-index
                                 :--suggest-missing-includes
                                 :--clang-tidy
                                 :--header-insertion=iwyu]
                           :capabilities (make-caps)})
  (vim.lsp.enable [:clangd]))

(fn gopls []
  "Configure gopls LSP server with specific options."
  (vim.lsp.config :gopls {:settings {:gopls {:analyses {:unusedparams true
                                                        :shadow true}
                                             :staticcheck true
                                             :experimentalPostfixCompletions true}}
                          :init_options {:usePlaceholders true
                                         :completeUnimported true}
                          :capabilities (make-caps)})
  (vim.lsp.enable [:gopls]))

(fn rust-analyzer []
  "Configure rust-analyzer LSP server with specific options."
  (vim.lsp.config :rust_analyzer
                  {:capabilities (make-caps)
                   :settings {:rust-analyzer {:checkOnSave {:allFeatures true
                                                            :overrideCommand [:cargo
                                                                              :clippy
                                                                              :--workspace
                                                                              :--message-format=json
                                                                              :--all-targets
                                                                              :--all-features]}}}})
  (vim.lsp.enable [:rust_analyzer]))

(fn lua-ls []
  "Configure lua_ls LSP server with specific options."
  (let [library {}
        path (vim.split package.path ";")]
    (table.insert path :lua/?.lua)
    (table.insert path :lua/?/init.lua)

    (fn add [lib]
      (each [_ p (ipairs (vim.fn.expand lib false true))]
        (let [real (vim.loop.fs_realpath p)]
          (when real (tset library real true)))))

    (add :$VIMRUNTIME)
    (add "~/.config/nvim")
    (add "~/.local/share/nvim/lazy/*")
    (vim.lsp.config :lua_ls
                    {:capabilities (make-caps)
                     :on_new_config (fn [config root]
                                      (let [libs (vim.tbl_deep_extend :force {}
                                                                      library)]
                                        (tset libs root nil)
                                        (tset (. config :settings :Lua
                                                 :workspace)
                                              :library libs)
                                        config))
                     :settings {:Lua {:runtime {:version :LuaJIT : path}
                                      :completion {:callSnippet :Both}
                                      :diagnostics {:globals [:vim]}
                                      :workspace {: library
                                                  :maxPreload 2000
                                                  :preloadFileSize 50000
                                                  :checkThirdParty false}
                                      :telemetry {:enable false}}}})
    (vim.lsp.enable [:lua_ls])))

(vim.api.nvim_create_autocmd :LspAttach
                             {:callback (fn [args]
                                          (let [bufnr args.buf
                                                client (vim.lsp.get_client_by_id args.data.client_id)]
                                            (when (= client.name :tsc)
                                              (vim.api.nvim_create_autocmd [:CursorHold
                                                                            :CursorHoldI]
                                                                           {:buffer bufnr
                                                                            :callback (fn []
                                                                                        (vim.lsp.buf.document_highlight))})
                                              (vim.api.nvim_create_autocmd [:CursorMoved
                                                                            :CursorMovedI]
                                                                           {:buffer bufnr
                                                                            :callback (fn []
                                                                                        (vim.lsp.buf.clear_references))})
                                              (vim.api.nvim_create_autocmd [:BufEnter
                                                                            :BufWritePost]
                                                                           {:buffer bufnr
                                                                            :callback (fn []
                                                                                        (vim.lsp.codelens.enable true
                                                                                                                 {: bufnr}))})
                                              (kmap :n :<leader>ll
                                                    (fn []
                                                      (vim.lsp.codelens.run))
                                                    {:buffer bufnr
                                                     :desc "Run code lens"})
                                              (kmap :n :<leader>lc
                                                    (fn []
                                                      (vim.lsp.buf.incoming_calls))
                                                    {:buffer bufnr
                                                     :desc "Incoming calls"})
                                              (kmap :n :<leader>lC
                                                    (fn []
                                                      (vim.lsp.buf.outgoing_calls))
                                                    {:buffer bufnr
                                                     :desc "Outgoing calls"})
                                              (kmap :n :<leader>lh
                                                    (fn []
                                                      (let [enabled (vim.lsp.inlay_hint.is_enabled {: bufnr})]
                                                        (vim.lsp.inlay_hint.enable (not enabled)
                                                                                   {: bufnr})))
                                                    {:buffer bufnr
                                                     :desc "Toggle inlay hints"})
                                              (kmap :n :<leader>li
                                                    (fn []
                                                      (vim.lsp.buf.code_action {:context {:only {1 :source.organizeImports}
                                                                                          :diagnostics {}}
                                                                                :apply true}))
                                                    {:buffer bufnr
                                                     :desc "Organize imports"})
                                              (kmap :n :<leader>lr
                                                    (fn []
                                                      (vim.lsp.buf.code_action {:context {:only {1 :source.removeUnusedImports}
                                                                                          :diagnostics {}}
                                                                                :apply true}))
                                                    {:buffer bufnr
                                                     :desc "Remove unused imports"})
                                              (kmap :n :<leader>ls
                                                    (fn []
                                                      (vim.lsp.buf.code_action {:context {:only {1 :source.sortImports}
                                                                                          :diagnostics {}}
                                                                                :apply true}))
                                                    {:buffer bufnr
                                                     :desc "Sort imports"}))))})

;; Module setup
{:setup (fn []
          ;; default servers
          (let [default-servers [:pyright
                                 :yamlls
                                 :vimls
                                 :html
                                 :cssls
                                 :dockerls
                                 :bashls
                                 :clojure_lsp
                                 :eslint
                                 :zls
                                 :jsonls
                                 :astro
                                 :racket_langserver
                                 :jdtls
                                 :fennel_ls
                                 :tsc
                                 :kotlin_lsp
                                 :sourcekit
                                 ;; :harper_ls
                                 ;; :oxlint
                                 ]]
            (each [_ ls (ipairs default-servers)]
              (let [cfg {:capabilities (make-caps)}]
                ;; (when (= ls :harper_ls)
                ;; (set cfg.filetypes [:gitcommit :markdown]))
                (when (= ls :tsc)
                  (set cfg.cmd tsc-cmd))
                (vim.lsp.config ls cfg)
                (vim.lsp.enable [ls]))))
          ;; custom servers
          (each [_ f (ipairs [clangd gopls rust-analyzer lua-ls])]
            (f))
          ;; diagnostics config
          (let [signs {:text {}}
                sev vim.diagnostic.severity]
            (tset (. signs :text) (. sev :ERROR) "")
            (tset (. signs :text) (. sev :WARN) "")
            (tset (. signs :text) (. sev :INFO) "")
            (tset (. signs :text) (. sev :HINT) "")
            (vim.diagnostic.config {:virtual_text false
                                    : signs
                                    :update_in_insert false
                                    :underline true
                                    :severity_sort true
                                    :float {:show_header false
                                            :focusable false
                                            :source :if_many
                                            :header ""
                                            :prefix ""}}))
          (vim.lsp.log.set_level :ERROR)
          (vim.api.nvim_create_autocmd :LspAttach
                                       {:callback (fn [args]
                                                    (let [bufnr args.buf
                                                          client (vim.lsp.get_client_by_id (. args.data
                                                                                              :client_id))]
                                                      (lsp-maps client bufnr)))}))}
