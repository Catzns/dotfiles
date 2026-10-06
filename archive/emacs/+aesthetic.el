;;; aesthetic --- -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:

(add-to-list 'default-frame-alist '(font . "JetBrainsMono NF-13"))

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

(use-package tokyo-night
  :custom
  (tokyo-night-flat-mode-line t)
  :config
  ;; At the time of writing, tokyo-night-after-load does not trigger on load-theme calls.
  ;; This will be a 1-line fix in the real source code, and I will submit it as a PR.
  ;; Until then, advice shall suffice.
  (define-advice tokyo-night--set-current (:after (theme) hook)
    (when (memq theme tokyo-night--variants)
      (run-hook-with-args 'tokyo-night-after-load-hook theme)))
  (defun tokyo-night--override (_theme)
    (tokyo-night-with-colors
      (custom-theme-set-faces
       'tokyo-night
       `(mode-line ((t (:background ,(if (display-graphic-p) tokyo-bg-dark tokyo-bg-darkest)))))
       `(mode-line-inactive ((t (:background ,tokyo-bg-dark :foreground ,tokyo-fg-gutter :underline ,(not (display-graphic-p))))))
       '(doom-modeline-panel ((t (:inherit 'mode-line))))
       `(line-number-current-line ((t (:background ,tokyo-bg-line))))
       `(highlight-indent-guides-character-face ((t (:foreground ,tokyo-indent))))
       `(highlight-indent-guides-top-character-face ((t (:foreground ,tokyo-fg-gutter))))
       '(hs-ellipsis ((t (:inherit (shadow default)))))
       `(separator-line ((t (:background "unspecified" :foreground ,tokyo-fg-gutter :underline t))))
       `(vertical-border ((t (:background ,tokyo-bg-dark :foreground ,tokyo-fg-gutter)))))))
  (add-hook 'tokyo-night-after-load-hook #'tokyo-night--override)
  (add-hook 'emacs-startup-hook (lambda () (load-theme 'tokyo-night t))))

(use-package auto-dim-other-buffers
  :custom
  (auto-dim-other-buffers-dim-on-switch-to-minibuffer nil)
  (auto-dim-other-buffers ((t (:background "unspecified"))))
  (auto-dim-other-buffers-hide ((t (:background "unspecified" :foreground "unspecified"))))
  (auto-dim-other-buffers-mode t)
  :init
  (put 'auto-dim  'face-alias 'auto-dim-other-buffers)
  (put 'auto-hide 'face-alias 'auto-dim-other-buffers-hide)
  (defface auto-dim-line-nr '((t (:background "unspecified" :foreground "unspecified")))
    "Active line number face to be used with auto-dim-other-buffers.")
  (defface auto-dim-separator'((t (:background "unspecified")))
    "separator-line face to be used with auto-dum-other-buffers.")
  :config
  (add-hook 'tokyo-night-after-load-hook
	    (lambda (_theme)
		(tokyo-night-with-colors
		  (custom-theme-set-faces
		   'tokyo-night
		   `(auto-dim ((t (:background ,tokyo-bg-dark))))
		   `(auto-hide ((t (:background ,tokyo-bg-dark :foreground ,tokyo-bg-dark))))
		   `(auto-dim-line-nr ((t (:background ,tokyo-bg-dark :foreground ,tokyo-line-nr))))
		   `(auto-dim-separator ((t (:background ,tokyo-bg-dark)))))
		  (custom-theme-set-variables
		   'tokyo-night
		   `(auto-dim-other-buffers-affected-faces
		     `((default auto-dim)
		       (fringe auto-dim)
		       (org-block auto-dim)
		       (org-hide auto-hide)
		       (line-number auto-dim)
		       (line-number-current-line auto-dim-line-nr)
		       (separator-line auto-dim-separator))))))))

(use-package doom-modeline
  :custom
  (doom-modeline-hud t)
  (doom-modeline-file-name-style 'relative-from-project)
  (doom-modeline-buffer-encoding 'nondefault)
  (doom-modeline-mode t)
  :config
  (setq-default mode-line-format
		'("%e" (:eval (when (mode-line-window-selected-p)
				(doom-modeline-format--main))))))

(use-package rainbow-delimiters
  :commands rainbow-delimiters-mode
  :hook (prog-mode . rainbow-delimiters-mode))

(use-package indent-bars
  :hook (prog-mode . indent-bars-mode)
  :custom
  (indent-bars-depth-update-delay 0)
  (indent-bars-no-descend-lists 'skip)
  (indent-bars-starting-column 0)
  (indent-bars-spacing-override 1)
  (indent-bars-color '(fill-column-indicator))
  (indent-bars-color-by-depth nil)
  (indent-bars-highlight-current-depth '(:face fringe :pattern "."))
  (indent-bars-pattern "."))

(provide '+aesthetic)
;;; +aesthetic.el ends here
