;; -*- lexical-binding: t; -*-
(use-package emacs
  :ensure nil
  :custom
  (minibuffer-visible-completions t)
  (completions-group t)
  (completions-auto-select 'second-tab)
  (read-extended-command-predicate 'command-completion-default-include-p)
  (global-completion-preview-mode t)
  (tab-always-indent 'complete)
  (fido-vertical-mode t))

(use-package marginalia
  :custom
  (marginalia-mode t))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(provide 'completers)
;;; completion.el ends here
