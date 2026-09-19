;; -*- lexical-binding: t; -*-

(use-package emacs
  :ensure nil
  :init
  (let ((user-custom-file (expand-file-name "lisp/custom.el" user-emacs-directory)))
    (unless (file-exists-p user-custom-file)
      (make-empty-file user-custom-file t))
    (setq custom-file user-custom-file))
  (load custom-file)
  (setq frame-title-format "%b - Emacs")
  :custom
  ;; I steal a lot (but not all) from newcomers presets here :]
  ;; Display
  (display-line-numbers 'visual)
  (global-hl-line-mode t)
  (truncate-lines t)
  (mode-line-compact t)
  ;; Mouse
  (context-menu-mode t)
  (save-interprogram-paste-before-kill t)
  (mouse-yank-at-point t)
  (mouse-drag-and-drop-region t)
  (mouse-drag-and-drop-region-cross-program t)
  (mouse-drag-mode-line-buffer t)
  (global-xref-mouse-mode t)
  ;; Editing
  (electric-pair-mode t)
  (repeat-mode t)
  (delete-selection-mode t)
  (editorconfig-mode t)
  (imenu-auto-rescan t)
  (column-number-mode t)
  (use-short-answers t)
  ;; Dired
  (dired-auto-revert-buffer t)
  (dired-mouse-drag-files t)
  (shell-command-prompt-show-cwd t)
  ;; Version Control
  (etags-regen-mode t)
  (vc-auto-revert-mode t)
  (vc-deduce-backend-nonvc-modes t)
  (vc-dir-save-some-buffers-on-revert t)
  (vc-find-revision-no-save t)
  (vc-follow-symlinks t)
  (vc-use-incoming-outgoing-prefixes t)
  ;; Completion
  (minibuffer-visible-completions t)
  (completions-group t)
  (completion-auto-select 'second-tab)
  (global-completion-preview-mode t)
  (tab-always-indent 'complete)
  ;; Packages
  (package-autosuggest-mode t)
  (package-menu-use-current-if-no-marks nil)
  ;; Programming
  (compilation-scroll-output 'first-error)
  :config
  (add-hook 'prog-mode-hook #'hs-minor-mode)
  (setq-default fringe-indicator-alist
		(cons '(truncation . nil) fringe-indicator-alist)))
(provide 'config)
;;; config.el ends here
