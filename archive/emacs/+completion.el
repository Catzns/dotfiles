;;; completion --- -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :custom
  (completions-group t)
  (completions-auto-select 'second-tab)
  (read-extended-command-predicate 'command-completion-default-include-p)
  (global-completion-preview-mode t)
  (tab-always-indent 'complete)
  :general-config
  ('completion-preview-active-mode-map
   "<TAB>" nil))

(use-package vertico
  :ensure (:files (:defaults "extensions/*"))
  :custom
  (vertico-count 12)
  (vertico-sort-function 'vertico-sort-length-alpha)
  (vertico-mode t))
(use-package vertico-directory
  :ensure nil
  :after vertico
  :general
  ('vertico-map
   "RET" #'vertico-directory-enter
   "DEL" #'vertico-directory-delete-char
   "M-DEL" #'vertico-directory-delete-word))
(use-package vertico-sort :ensure nil :after vertico)

(use-package corfu
  :hook ((text-mode
          prog-mode
          shell-mode
          eshell-mode) . corfu-mode)
  :custom
  (corfu-count 12)
  (corfu-preselect 'prompt)
  (corfu-preselect)
  :general-config
  ('corfu-map "RET" nil))

(use-package consult)

(use-package marginalia
  :custom
  (marginalia-mode t))

(use-package orderless
  :custom
  (completion-styles '(orderless basic))
  (completion-category-overrides '((file (styles partial-completion))))
  (completion-pcm-leading-wildcard t))

(provide '+completion)
;;; +completion.el ends here
