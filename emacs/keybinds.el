;; -*- lexical-binding: t; -*-
(use-package general
  :ensure (:wait t)
  :config
  (general-create-definer leader-def
    :states '(emacs normal)
    :prefix-map 'leader-map
    :prefix "SPC"
    :non-normal-prefix "C-c"))

(kbd "ESC")
(use-package evil
  :custom
  (evil-want-keybinding nil)
  (evil-split-window-below t)
  (evil-vsplit-window-right t)
  (evil-want-C-u-delete t)
  (evil-want-C-u-scroll t)
  (evil-want-minibuffer t)
  (evil-ex-interactive-search-highlight 'selected-window)
  (evil-kbd-macro-suppress-motion-error t)
  (evil-motion-state-modes nil)
  (evil-emacs-state-modes nil)
  :general-config
  ;; Global Vim Remaps
  ; Improved basic movement
  ([remap evil-next-line] #'evil-next-visual-line
   [remap evil-previous-line] #'evil-previous-visual-line)
  ('normal
   "H" #'user/evil-dwim-first-non-blank
   "L" #'user/evil-dwim-end-of-line
   ;; Easy window switching
   "M-h" #'evil-window-left
   "M-j" #'evil-window-down
   "M-k" #'evil-window-up
   "M-l" #'evil-window-right
   ;; Easy window resizing
   "M-<left>" #'shrink-window-horizontally
   "M-<down>" #'shrink-window
   "M-<up>" #'enlarge-window
   "M-<right>" #'enlarge-window-horizontally)
  ('visual
   "<" #'user/evil-visual-indent-backward
   ">" #'user/evil-visual-indent-forward)
  ;; Basic <leader> keys
  (leader-def
   ":" #'("Run Command" . execute-extended-command))
  ;; Rebind ESC to C-g equivalent
  ('normal "<escape>" #'("Quit Command" . keyboard-quit))
  ('normal 'minibuffer-mode-map "<escape>" #'("Exit Minibuffer" . minibuffer-keyboard-quit))
  :config
  (defun user/evil-always-forward (_count)
    "Advice added to evil-search to keep its direction consistent"
    (setq isearch-forward t))
  (advice-add #'evil-search-next :before #'user/evil-always-forward)
  (advice-add #'evil-search-previous :before #'user/evil-always-forward)

  (defun user/evil-dwim-end-of-line ()
    "Use the correct end-of-line function based on the state of 'truncate-lines"
    (interactive)
    (if truncate-lines
	(evil-end-of-line)
      (evil-end-of-visual-line)))
  (defun user/evil-dwim-first-non-blank ()
    "Use the correct first-non-blank function based on the state of 'truncate-lines"
    (interactive)
    (if truncate-lines
	(evil-first-non-blank)
      (evil-first-non-blank-of-visual-line)))

  ;; Improved visual indent shifting
  (defun user/evil-visual-indent-backward (beg end)
    (interactive "r")
    (evil-shift-left beg end)
    (evil-normal-state)
    (evil-visual-restore))
  (defun user/evil-visual-indent-forward (beg end)
    (interactive "r")
    (evil-shift-right beg end)
    (evil-normal-state)
    (evil-visual-restore))

  (add-to-list 'evil-insert-state-modes 'minibuffer-mode)
  ;; Change cursor type per evil state in terminal frames
  (unless (display-graphic-p)
    (defvar user/terminal-cursor-codes
      '((box . "2")
	(bar . "6")
	(hbar . "4")))
    (define-advice evil-refresh-cursor (:after (&optional _state _buffer) refresh-terminal-cursor)
      (let* ((cursor-name (if (listp cursor-type) (car cursor-type) cursor-type))
	     (cursor-code (or (cdr (assq cursor-name user/terminal-cursor-codes)) "2")))
	(send-string-to-terminal (concat "\033[" cursor-code " q")))))

  (evil-mode t))

(use-package evil-collection
  :after evil
  :custom
  (evil-collection-setup-minibuffer t)
  :general-config
  ('normal
   "M-o" #'evil-collection-unimpaired-insert-newline-below
   "M-O" #'evil-collection-unimpaired-insert-newline-above)
  :config
  (evil-collection-init))

(use-package evil-surround
  :after evil
  :commands
  (evil-surround-edit
   evil-Surround-edit
   evil-surround-region
   evil-Surround-region
   evil-surround-line
   evil-surround-change
   evil-surround-delete)
  :custom
  (global-evil-surround-mode t)
  :config
  ;; Kill the stock bindings
  (evil-define-key 'visual evil-surround-mode-map "S" nil)
  (evil-define-key 'visual evil-surround-mode-map "gS" nil)
  ;; And add new ones
  (evil-define-key 'normal evil-surround-mode-map "s" #'evil-surround-edit)
  (evil-define-key 'normal evil-surround-mode-map "S" #'evil-Surround-edit)
  (evil-define-key 'visual evil-surround-mode-map "s" #'evil-surround-region))

(use-package evil-commentary
  :after evil
  :commands
  (evil-commentary
   evil-commentary-yank
   evil-commentary-line
   evil-commentary-yank-line)
  :config
  ;; (evil-define-key 'normal evil-commentary-mode-map "gy" nil)
  ;; (evil-define-key 'normal evil-commentary-mode-map (kbd "S-/") nil)
  (evil-commentary-mode t))

(use-package evil-lion
  :after evil
  :commands (evil-lion-left evil-lion-right)
  :custom
  (evil-lion-mode t))

(use-package evil-traces
  :after evil
  :config
  (evil-traces-use-diff-faces)
  (evil-traces-mode t))

(use-package evil-anzu
  :after evil
  :custom
  (global-anzu-mode t))

(use-package emacs
  :ensure nil
  :custom
  ;; Hideshow
  (hs-show-indicators t)
  (hs-hide-comments-when-hiding-all nil)
  ;; Which Key
  (which-key-allow-imprecise-fit t)
  (which-key-dont-use-unicode nil)
  (which-key-compute-remaps t)
  (which-key-idle-delay 0.2)
  (which-key-show-early-on-C-h t)
  (which-key-sort-order 'which-key-prefix-then-key-order)
  (which-key-replacement-alist
   (append which-key-replacement-alist
	   '((("[^1]$" . ".*digit-argument$") . t))))
  (which-key-mode t)
  :config
  (add-hook 'which-key-init-buffer-hook
	    (lambda () (setq display-line-numbers nil)))
  (add-hook 'prog-mode-hook #'hs-minor-mode))

(provide 'keybinds)
;;; keybinds.el ends here
