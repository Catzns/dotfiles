;;; $DOOMDIR/config.el -*- lexical-binding: t; -*-

(use-package! doom
  :custom
  (doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 13.0))
  (doom-serif-font (font-spec :family "GoMono Nerd Font" :size 13.0))
  (doom-symbol-font doom-font)
  (doom-variable-pitch-font (font-spec :family "Noto Serif" :size 12.0)))

(use-package! emacs
  :custom
  ;; Display
  (display-line-numbers-type 'visual)
  (mode-line-compact t)
  (global-hl-line-sticky-flag nil)
  (fill-column 74)
  (server-client-instructions nil)
  ;; Mouse
  (context-menu-mode t)
  (save-interprogram-paste-before-kill t)
  (mouse-drag-and-drop-region t)
  (mouse-drag-and-drop-region-cross-program t)
  (mouse-drag-mode-line-buffer t)
  (global-xref-mouse-mode t)
  ;; Editing
  (repeat-mode t)
  (repeat-echo-function 'ignore)
  (delete-selection-mode t)
  (imenu-auto-rescan t)
  (scroll-margin 4)
  (hscroll-margin 8)
  ;; Directory
  (dired-mouse-drag-files t)
  (dired-hide-details-preserved-columns '(1))
  (shell-command-prompt-show-cwd t)
  ;; Version Control
  (etags-regen-mode t)
  (vc-auto-revert-mode t)
  (vc-dir-save-some-buffers-on-revert t)
  (vc-find-revision-no-save t)
  (vc-use-incoming-outgoing-prefixes t))

;;; Completion
(use-package! vertico
  :defer t
  :custom
  (vertico-count 15)
  (vertico-sort-function 'vertico-sort-length-alpha)
  (completion-pcm-leading-wildcard t))
(with-eval-after-load 'corfu-auto
  (setq corfu-auto nil))

;;; Directory
(when (modulep! :emacs dired +dirvish)
;;;###autoload
  (defun +default/dired ()
    "Open a directory in dirvish."
    (interactive)
    (let ((current-prefix-arg 4))
      (call-interactively #'dirvish-dwim)))
  (define-advice dirvish--create-parent-windows (:around (fn &rest args) no-preserve-detail)
    (let ((dired-hide-details-preserved-columns nil))
      (apply fn args))))

;;; Terminal
(use-package! ghostel
  :defer t
  :custom
  (ghostel-module-auto-install 'download))

;;; Zen
;; (when (modulep! :ui zen)
;;   (setq! writeroom-added-width-left (+ display-line-numbers-width 2)
;;          writeroom-mode-line t
;;          writeroom-width fill-column
;;          visual-fill-column-adjust-for-text-scale nil)
;;   ;; Start writeroom automatically in these modes
;;   (dolist (mode '(org-mode markdown-ts-mode Info-mode Man-mode))
;;     (add-hook (intern (format "%s-hook" (symbol-name mode))) #'writeroom-mode))
;;   ;; Don't need no text scaling
;;   (after! writeroom-mode
;;     (remove-hook 'writeroom-local-effects #'+zen-enable-text-scaling-mode-h))
;;   (after! mixed-pitch
;;     (dolist (face '(info-node info-header-node info-menu-header
;;                     info-xref info-xref-visited info-header-xref))
;;       (add-to-list 'mixed-pitch-fixed-pitch-faces face)))
;;   ;; Widen DOOM docs to acceptable levels
;;   (after! doom-docs
;;     (add-hook! 'doom-docs-mode-hook
;;       (setq-local writeroom-width 85)
;;       (writeroom-adjust-width nil))))

;;; Langs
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
  :custom
  (org-directory "~/Documents/Org/"))
;; JS
(when (modulep! :lang javascript)
  (setq js-indent-level 2))
;; Zsh
(when (modulep! :lang sh)
  (add-to-list 'auto-mode-alist '("zshrc" . sh-mode)))

(load! "+binds.el")
(load! "+aesthetic.el")
