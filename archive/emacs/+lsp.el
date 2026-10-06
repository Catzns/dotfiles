;;; lsp --- -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(use-package emacs
  :ensure nil
  :hook (prog-mode . flymake-mode)
  :custom
  (eglot-autoshutdown t))

(provide '+lsp)
;;; +lsp.el ends here
