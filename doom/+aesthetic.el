;;; aesthetic --- -*- lexical-binding: t; -*-
(use-package! emacs
  :config
  ;; Disable fringe indicators
  (setq-default fringe-indicator-alist
                (cons '(truncation . nil) fringe-indicator-alist))
  ;; Replace vertical-border with window-divider in graphical frames
  (when (display-graphic-p)
    (setq window-divider-default-places t
          window-divider-default-right-width 1
          window-divider-default-bottom-width 1)
    (window-divider-mode t))
  ;; Replace vertical-border character in terminal frames
  (unless (display-graphic-p)
    (let ((display-table (or standard-display-table (make-display-table))))
      (set-display-table-slot display-table 'vertical-border (make-glyph-code ?│))
      (setq standard-display-table display-table)))
  ;; Highlight visual instead of literal lines
  (defun +hl-line-range ()
    (save-excursion
      (cons (progn (beginning-of-visual-line) (point))
            (progn (beginning-of-visual-line 2) (point)))))
  (setq hl-line-range-function #'+hl-line-range)
  (setq doom-theme 'tokyo-night))

(define-advice +dashboard-draw-ascii-banner-fn (:override () logo)
  (propertize
   (string-join
    '("\n            .d#%%%8888%%%#b.            "
      "        1%8%U'````````````'U%8%l        "
      "     d8U:` ` `    <3#%$$$b  ` `:08b     "
      "   d8U'               )%@%%)     '08b   "
      "  dU        d$$$88@&#%%@@@P         0b  "
      " dU        (&&&&&(`     ``           0b "
      ":u          ':0788$:,,                u:"
      "H.               >e8&&#%3>            .H"
      "H.       ,d%%$$%&&&7'`                .H"
      ":n      (#%%&%(''`                   .n:"
      " 9n      (#%%&&@::..      ..        .nP "
      "  9n      ':##%&&@@@&&$&%7$@&)    ..nP  "
      "   98n,            ,..)&@7$'`  ..,n8P   "
      "     98l:     <3##%%$$$'  .....:n8P     "
      "        9%8%l,............,1%8%P        "
      "            '9#%%%8888%%%#P'            ")
    "\n")
   'face '+dashboard-banner))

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
       `(dirvish-hl-line-inactive ((t (:inherit hl-line-nonselected))))
       ;; Org-modern
       `(org-modern-date-active ((t (:foreground ,tokyo-cyan :inherit org-modern-label))))
       `(org-modern-date-inactive ((t (:foreground ,tokyo-git-change :inherit org-modern-label))))
       `(org-modern-time-active ((t (:inherit org-modern-date-active))))
       `(org-modern-time-inactive ((t (:inherit org-modern-date-inactive))))
       `(org-modern-progress-complete ((t (:background ,tokyo-terminal-blk))))
       `(org-modern-progress-incomplete ((t (:background ,tokyo-bg-dark))))
       `(org-modern-done ((t (:foreground ,tokyo-green :inherit org-modern-label))))
       `(org-modern-internal-target ((t (:foreground ,tokyo-comment :inherit org-modern-label))))
       `(org-modern-radio-target ((t (:inherit org-modern-internal-target))))
       `(org-modern-tag ((t (:weight light :foreground ,tokyo-fg-muted :inherit org-modern-label))))
       `(org-modern-todo ((t (:weight semibold :inherit (org-todo org-modern-label)))))
       `(org-modern-priority ((t (:weight semibold :inherit (org-priority org-modern-label)))))
       `(org-modern-horizontal-rule ((t (:underline (:color ,tokyo-fg-gutter))))))))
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
  (doom-modeline-position-column-line-format '("%l:%C"))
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

;; I don't like the stock DOOM zen module
(use-package! olivetti
  :defer t
  :hook (org-mode markdown-ts-mode)
  :init
  (add-hook! ('olivetti-mode-hook)
    (with-current-buffer (current-buffer)
      (if olivetti-mode
          (progn
            (mixed-pitch-mode 1)
            (run-with-timer 0 nil #'text-scale-set 1))
        ;;text-scale needs to defer until Olivetti can hook into text-scale-mode at startup
        (mixed-pitch-mode -1)
        (run-with-timer 0 nil #'text-scale-set 0))))
  (map!
   :map 'doom-leader-toggle-map
   "z" '("Zen mode" . olivetti-mode))
  :custom
  (olivetti-body-width fill-column)
  (olivetti-style nil)
  :config
  (define-advice olivetti-scale-width (:around (fun &rest args) mixed-pitch)
    (let ((width (apply fun args)))
      (if (bound-and-true-p mixed-pitch-mode)
          (let ((scale (/ (aref (font-info (font-xlfd-name doom-font t nil)) 11)
                          (float (aref (font-info (font-xlfd-name doom-variable-pitch-font t nil)) 11)))))
            (floor (/ width scale)))
        width)))
  (after! doom-docs
    (add-to-list 'doom-docs-view-mode-alist '(olivetti-mode . -1))))
(use-package! mixed-pitch
  :defer t
  :config
  (dolist (face '(solaire-line-number-face
                  org-date
                  org-footnote
                  org-special-keyword
                  org-property-value
                  org-ref-cite-face
                  org-tag
                  org-todo-keyword-todo
                  org-todo-keyword-habt
                  org-todo-keyword-done
                  org-todo-keyword-wait
                  org-todo-keyword-kill
                  org-todo-keyword-outd
                  org-todo
                  org-done
                  font-lock-comment-face))
    (add-to-list 'mixed-pitch-fixed-pitch-faces face)))

;;; +aesthetic.el ends here
