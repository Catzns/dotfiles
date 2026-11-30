;;; aesthetic --- -*- lexical-binding: t; -*-
(use-package! emacs
  :custom
  ;; Replace vertical-border with window-divider in graphical frames
  (when (display-graphic-p)
    (setq window-divider-default-places t
          window-divider-default-right-width 1
          window-divider-default-bottom-width 1)
    (window-divider-mode t))
  :config
  ;; Replace vertical-border character in terminal frames
  (unless (display-graphic-p)
    (let ((display-table (or standard-display-table (make-display-table))))
      (set-display-table-slot display-table 'vertical-border (make-glyph-code ?│))
      (setq standard-display-table display-table)))
  (setq doom-theme 'tokyo-night))

(use-package! tokyo-night
  :defer t
  :custom
  (tokyo-night-flat-mode-line t)
  :config
  ;; At the time of writing, tokyo-night-after-load does not trigger on load-theme calls.
  ;; This will be a 1-line fix in the real source code, and I will submit it as a PR.
  ;; Until then, advice shall suffice.
  (define-advice tokyo-night--set-current (:after (theme) run-override)
    (when (memq theme tokyo-night--variants)
      (run-hook-with-args 'tokyo-night-after-load-hook theme)))
  (defun tokyo-night--override (_theme)
    (tokyo-night-with-colors
      (custom-theme-set-faces
       'tokyo-night
       ;; Standard
       `(mode-line ((((type tty)) (:background ,tokyo-bg-dark :underline (:color ,tokyo-fg-gutter)))
                    (t (:background ,tokyo-bg-dark))))
       `(mode-line-inactive ((((type tty)) (:background ,tokyo-bg-dark :foreground ,tokyo-bg-dark :underline (:color ,tokyo-fg-gutter)))
                             (t (:background ,tokyo-bg-dark :foreground ,tokyo-bg-dark))))
       '(doom-modeline-panel ((t (:inherit 'mode-line))))
       `(line-number-current-line ((t (:background ,tokyo-bg-line))))
       '(hs-ellipsis ((t (:inherit (shadow default)))))
       `(separator-line ((t (:background "unspecified" :foreground ,tokyo-fg-gutter :underline t))))
       `(vertical-border ((t (:background ,tokyo-bg-dark :foreground ,tokyo-fg-gutter))))
       ;; Diredfl
       `(diredfl-compressed-file-name ((t (:foreground ,tokyo-blue-dark))))
       `(diredfl-compressed-file-suffix ((t (:foreground ,tokyo-blue-dark))))
       `(diredfl-date-time ((t (:foreground ,tokyo-comment))))
       `(diredfl-deletion ((t (:foreground ,tokyo-red))))
       `(diredfl-deletion-file-name ((t (:foreground ,tokyo-red-dark))))
       `(diredfl-dir-heading ((t (:foreground ,tokyo-teal-dark))))
       `(diredfl-dir-name ((t (:foreground ,tokyo-blue))))
       `(diredfl-dir-priv ((t (:foreground ,tokyo-blue))))
       `(diredfl-exec-priv ((t (:foreground ,tokyo-green))))
       `(diredfl-executable-tag ((t (:foreground ,tokyo-green))))
       `(diredfl-file-name ((t (:foreground ,tokyo-fg))))
       `(diredfl-file-suffix ((t (:foreground ,tokyo-fg))))
       `(diredfl-flag-mark ((t (:foreground ,tokyo-yellow))))
       `(diredfl-flag-mark-line ((t (:background "unspecified"))))
       `(diredfl-ignored-file-name ((t (:foreground ,tokyo-git-delete))))
       `(diredfl-link-priv ((t (:foreground ,tokyo-cyan))))
       `(diredfl-no-priv ((t (:foreground ,tokyo-comment))))
       `(diredfl-number ((t (:foreground ,tokyo-orange))))
       `(diredfl-other-priv ((t (:foreground ,tokyo-git-change))))
       `(diredfl-rare-priv ((t (:foreground ,tokyo-magenta-hot))))
       `(diredfl-read-priv ((t (:foreground ,tokyo-yellow))))
       `(diredfl-symlink ((t (:foreground ,tokyo-cyan))))
       `(diredfl-tagged-autofile-name ((t (:foreground ,tokyo-magenta))))
       `(diredfl-write-priv ((t (:foreground ,tokyo-red))))
       ;; Dirvish
       `(dirvish-hl-line ((t (:inherit hl-line))))
       `(dirvish-hl-line-inactive ((t (:inherit hl-line-nonselected)))))))
  (add-hook 'tokyo-night-after-load-hook #'tokyo-night--override))

(use-package! auto-dim-other-buffers
  :hook doom-load-theme
  :custom
  (auto-dim-other-buffers-dim-on-switch-to-minibuffer nil)
  :config
  (add-hook! 'tokyo-night-after-load-hook
    (tokyo-night-with-colors
      (custom-theme-set-faces! 'tokyo-night
        `(auto-dim-other-buffers :background ,tokyo-bg-dark)
        `(auto-dim-other-buffers-hide :background ,tokyo-bg-dark :foreground ,tokyo-bg-dark))
      (custom-theme-set-variables
       'tokyo-night
       '(auto-dim-other-buffers-affected-faces
         '((default auto-dim-other-buffers)
           (fringe auto-dim-other-buffers)
           (org-block auto-dim-other-buffers)
           (org-hide auto-dim-other-buffers-hide)
           (line-number auto-dim-other-buffers)
           (line-number-current-line auto-dim-other-buffers)
           (separator-line auto-dim-other-buffers)))))))

(use-package! doom-modeline
  :defer t
  :custom
  (doom-modeline-hud t)
  :config
  (define-advice doom-modeline--create-hud-image
      (:filter-args (args) fill-hud-bg)
    (setf (nth 1 args) 'doom-modeline) args))
(advice-remove 'doom-modeline--create-hud-image 'fill-hud-bg)

(use-package! rainbow-delimiters
  :commands rainbow-delimiters-mode
  :hook (prog-mode . rainbow-delimiters-mode))


(use-package! indent-bars
  :defer t
  :custom
  (indent-bars-depth-update-delay 0)
  (indent-bars-no-descend-lists 'skip)
  (indent-bars-starting-column 0)
  (indent-bars-color '(fill-column-indicator))
  (indent-bars-color-by-depth nil)
  (indent-bars-highlight-current-depth '(:face fringe :pattern "."))
  (indent-bars-pattern ".")
  :config
  (add-hook! 'lisp-mode-hook (setq-local indent-bars-spacing-override 1)))
