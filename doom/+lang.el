;;; $DOOMDIR/+lang.el -*- lexical-binding: t; -*-

(use-package! eglot
  :defer t
  :custom
  ;; Don't want auto-formatting, leave this to dedicated tools
  (eglot-ignored-server-capabilities '(:documentFormattingProvider
                                       :documentRangeFormattingProvider
                                       :documentOnTypeFormattingProvider)))
(use-package! treesit
  :defer t
  :custom
  (treesit-auto-install-grammar 'always)
  :config
  (let ((modes '(("\\.toml" . toml-ts-mode))))
    (dolist (mode modes) (add-to-list 'auto-mode-alist mode))))
(use-package! apheleia
  :defer t
  :config
  (setf (alist-get 'stylua apheleia-formatters) '("stylua" "-s" "-")))
;; Org
(use-package! org
  :defer t
  :when (modulep! :lang org)
  :init
  (add-hook 'org-mode-hook #'+org-pretty-mode)
  (defun +org-capture-journal-find ()
    (expand-file-name +org-capture-journal-file org-directory))
  (setq +org-capture-todo-file "Tasks.org"
        +org-capture-notes-file "Notes.org"
        +org-capture-journal-file "Journal.org")
  :custom
  (org-directory "~/Documents/Org/")
  (org-pretty-entities t)
  (org-image-max-width 0.75)
  :config
  ;; No idea why this doesn't work in :custom but hey
  (setq! org-capture-templates '(("n" "Note" entry (file+headline +org-capture-notes-file "Fleeting")
                                  "* %u %?" :prepend t)
                                 ("j" "Journal" entry (file+olp+datetree +org-capture-journal-find)
                                  "%u %?" :prepend t :time-prompt t :tree-type month)
                                 ("s" "Schedule" entry (file+headline +org-capture-todo-file "Tasks")
                                  "* TODO %T %?" :time-prompt t)
                                 ("t" "Todo" entry (file+headline +org-capture-todo-file "Todos")
                                  "* TODO %?" :prepend t))))
;; JS
(when (modulep! :lang javascript)
  (setq js-indent-level 2))
;; Zsh
(when (modulep! :lang sh)
  (add-to-list 'auto-mode-alist '("zshrc" . sh-mode)))

;;; +lang.el ends here
