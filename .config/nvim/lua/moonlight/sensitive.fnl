;; Files that may hold passwords, keys or other private data. They are never given to
;; Copilot, and leave no undo or swap files behind.

;; Lua patterns, matched against the lower-case file name
(local names ["^%.env"
              "%.env$"
              "%.env%."
              "^%.?envrc"
              :secret
              :credential
              :passw
              "%.pem$"
              "%.key$"
              "%.p12$"
              "%.pfx$"
              "%.kdbx$"
              "%.gpg$"
              "%.asc$"
              "%.age$"
              "%.tfvars"
              "%.tfstate"
              "%.journal$"
              "%.ovpn$"
              "^id_%w+$"
              "^%.npmrc$"
              "^%.netrc$"
              "^%.pgpass$"
              "^%.pypirc$"
              "^%.htpasswd$"
              "^%.git%-credentials$"
              "^docker%-compose%.override%.ya?ml$"
              "^kubeconfig"
              "^u2f_"
              "^accounts%.conf$"
              "^hosts%.yml$"
              "history$"])

;; Matched against the whole lower-case path. pass edits files in /dev/shm.
(local paths ["/%.ssh/"
              "/%.gnupg/"
              "/%.aws/"
              "/%.kube/"
              "/%.password%-store/"
              "/github%-copilot/"
              "/share/backup/"
              "/share/gpg%-unlock/"
              "^/dev/shm/"
              "^/run/user/"])

(fn matches-any? [patterns text]
  (accumulate [found false _ pattern (ipairs patterns) &until found]
    (not= nil (text:find pattern))))

(fn sensitive? [path]
  "Whether a file may hold private data, going by its name and place"
  (let [full (: (vim.fn.fnamemodify path ":p") :lower)
        ;; Also look where a link points to
        real (: (or (vim.uv.fs_realpath path) path) :lower)
        check (fn [p]
                (or (matches-any? names (vim.fs.basename p))
                    (matches-any? paths p)))]
    (and (not= path "") (or (check full) (check real)))))

(fn protect-buffer [bufnr]
  "Keep the contents of a sensitive buffer out of undo and swap files"
  (when (sensitive? (vim.api.nvim_buf_get_name bufnr))
    (tset (. vim.bo bufnr) :undofile false)
    (tset (. vim.bo bufnr) :swapfile false)))

{: sensitive? : protect-buffer}
