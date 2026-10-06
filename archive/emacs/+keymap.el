;;; keymap --- -*- lexical-binding: t; -*-
;;; Commentary:
;;; Code:
(defun +find-config-file ()
  "Uses `find-file' inside the user config directory."
  (interactive)
  (let ((default-directory (expand-file-name "lisp/" user-emacs-directory)))
    (call-interactively #'find-file)))

(use-package general
  :ensure (:wait t)
  :config
  (general-create-definer leader-def
    :states '(emacs normal)
    :keymaps 'override
    :prefix-command 'leader-map
    :prefix "<SPC>"
    :non-normal-prefix "C-c")
  (general-create-definer file-def :prefix-command 'file-map)
  (general-create-definer buffer-def :prefix-command 'buffer-map)
  (leader-def
    "b" '("buffer" . buffer-map)
    "h" '("help"   . help-map)
    "f" '("file"   . file-map)

    "." '("Repeat complex command" . repeat-complex-command))
  (buffer-def
    "n" '("Next buffer" . next-buffer)
    "p" '("Previous buffer" . previous-buffer))
  (file-def
    "c" '("Find config file" . +find-config-file)
    "f" '("Find file" . find-file)
    "k" '("Kill buffer" . kill-buffer)))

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
  :config
  (defun +evil-always-forward (_count)
    "advice added to evil-search to keep its direction consistent"
    (setq isearch-forward t))
  (advice-add #'evil-search-next :before #'+evil-always-forward)
  (advice-add #'evil-search-previous :before #'+evil-always-forward)

  (defun +evil-yank-highlight (beg end &optional _type _register _yank-handler)
    "highlight the affected region of an evil yank operation"
    (pulse-momentary-highlight-region beg end))
  (advice-add #'evil-yank :after #'+evil-yank-highlight)

  ;; Add complete-at-point functionality to Vim's completion keys
  (advice-add #'evil-complete-next :before #'completion-at-point)
  (advice-add #'evil-complete-previous :before #'completion-at-point)

  (evil-define-motion +evil-dwim-end-of-line (count)
    "use the correct end-of-line function based on the state of 'truncate-lines"
    (if truncate-lines
	(evil-end-of-line count)
      (evil-end-of-visual-line count)))
  (defun +evil-dwim-first-non-blank ()
    "use the correct first-non-blank function based on the state of 'truncate-lines"
    (interactive)
    (if truncate-lines
	(evil-first-non-blank)
      (evil-first-non-blank-of-visual-line)))

  ;; improved visual indent shifting
    (defun +evil-visual-shift-left (beg end &optional count preserve-empty)
        (interactive "r\np")
        (evil-shift-left beg end count preserve-empty)
        (evil-normal-state)
        (evil-visual-restore))
    (defun +evil-visual-shift-right (beg end &optional count preserve-empty)
        (interactive "r\np")
        (evil-shift-right beg end count preserve-empty)
        (evil-normal-state)
        (evil-visual-restore))

  ;; Commenting
  (evil-define-operator +evil-comment (beg end)
    "Comment or uncomment lines specified in a motion"
    :type line
    (comment-or-uncomment-region beg end))

  ;; Adaptive window splitting
  (evil-define-motion +evil-window-split-straight (&optional count file)
    (if (< (* 3 (window-height)) (window-width))
	(evil-window-split count file)
      (evil-window-vsplit count file)))
  (evil-define-motion +evil-window-split-across (&optional count file)
    (if (> (* 3 (window-height)) (window-width))
	(evil-window-split count file)
      (evil-window-vsplit count file)))
  (evil-define-motion +evil-window-new-straight (&optional count file)
    (if (< (* 3 (window-body-height)) (window-body-width))
	(evil-window-new count file)
      (evil-window-vnew count file)))
  (evil-define-motion +evil-window-new-across (&optional count file)
    (if (> (* 3 (window-body-height)) (window-body-width))
	(evil-window-new count file)
      (evil-window-vnew count file)))

  (fset 'help-map help-map)
  (add-to-list 'evil-insert-state-modes 'minibuffer-mode)
  ;; Change cursor type per evil state in terminal frames
  (unless (display-graphic-p)
    (defvar +terminal-cursor-codes
      '((box . "2")
	(bar . "6")
	(hbar . "4")))
    (define-advice evil-refresh-cursor (:after (&optional _state _buffer) refresh-terminal-cursor)
      (let* ((cursor-name (if (listp cursor-type) (car cursor-type) cursor-type))
	     (cursor-code (or (cdr (assq cursor-name +terminal-cursor-codes)) "2")))
	(send-string-to-terminal (concat "\033[" cursor-code " q")))))

  (evil-mode t)
  :general-config
  ;; Global Vim Remaps
  ([remap evil-next-line] #'evil-next-visual-line
   [remap evil-previous-line] #'evil-previous-visual-line)
  ('(normal visual operator)
   "H" #'+evil-dwim-first-non-blank
   "L" #'+evil-dwim-end-of-line)
  ('normal
   ;; Easy window switching
   "M-h"       #'evil-window-left
   "M-j"       #'evil-window-down
   "M-k"       #'evil-window-up
   "M-l"       #'evil-window-right
   ;; Easy window resizing
   "M-<left>"  #'shrink-window-horizontally
   "M-<down>"  #'shrink-window
   "M-<up>"    #'enlarge-window
   "M-<right>" #'enlarge-window-horizontally
   "gc"        #'+evil-comment)
  ('visual
   "gc"        #'+evil-comment
   "<"         #'+evil-visual-shift-left
   ">"         #'+evil-visual-shift-right)
  ('insert
   "<backtab>" #'+literal-tab)
  ;; Basic <leader> keys
  (leader-def
    ":" '("Run command"            . execute-extended-command)
    "w" '("window"                 . evil-window-map))
  ;; Rebind ESC to C-g equivalent
  ('normal "<escape>"                      #'keyboard-quit)
  ('normal 'minibuffer-mode-map "<escape>" #'minibuffer-keyboard-quit)

  ;; Renaming prefix keymaps to have a literate display in which-key
  ;; [W]indows
  ('evil-window-map
   "C-h"       nil
   "C-j"       nil
   "C-k"       nil
   "C-l"       nil
   ":"         nil
   "S"         nil
   "v"         nil
   "g"         nil
   "C-="       nil
   "C-_"       nil
   "C-b"       nil
   "C-c"       nil
   "C-f"       nil
   "C-n"       nil
   "C-o"       nil
   "C-p"       nil
   "C-q"       nil
   "C-r"       nil
   "C-s"       nil
   "C-t"       nil
   "C-v"       nil
   "C-w"       nil
   "C-x"       nil
   "C-S-h"     nil
   "C-S-j"     nil
   "C-S-k"     nil
   "C-S-l"     nil
   "C-S-r"     nil
   "C-S-s"     nil
   "C-S-w"     nil
   "C-<left>"  nil
   "C-<down>"  nil
   "C-<up>"    nil
   "C-<right>" nil
   "<tab>"     nil
   "<backtab>" nil
   "+"         '("Increase window height"   . evil-window-increase-height)
   "-"         '("Decrease window height"   . evil-window-decrease-height)
   "1"         '("0 Digit argument"         . evil-window-digit-argument)
   "<"         '("Decrease window width"    . evil-window-decrease-width)
   "="         '("Balance window sizes"     . balance-windows)
   ">"         '("Increase window width"    . evil-window-increase-width)
   "H"         '("Move window to left"      . evil-window-move-far-left)
   "J"         '("Move window to bottom"    . evil-window-move-very-bottom)
   "K"         '("Move window to top"       . evil-window-move-very-top)
   "L"         '("Move window to right"     . evil-window-move-far-right)
   "N"         '("New window straight"      . +evil-window-new-straight)
   "R"         '("Rotate window CW"         . evil-window-rotate-upwards)
   "S"         '("Split window straight"    . +evil-window-split-straight)
   "T"         '("Send window to new tab"   . tab-window-detach)
   "W"         '("Previous window"          . evil-window-prev)
   "_"         '("Set window height"        . evil-window-set-height)
   "b"         '("Go to bottom window"      . evil-window-bottom-right)
   "c"         '("Close window"             . evil-window-delete)
   "f"         '("Find file at point"       . ffap-other-window)
   "h"         '("Go to window left"        . evil-window-left)
   "j"         '("Go to window below"       . evil-window-down)
   "k"         '("Go to window above"       . evil-window-up)
   "l"         '("Go to window right"       . evil-window-right)
   "n"         '("New window across"        . +evil-window-new-across)
   "o"         '("Close other windows"      . delete-other-windows)
   "p"         '("Go to most recent buffer" . evil-window-mru)
   "q"         '("Quit in window"           . evil-quit)
   "r"         '("Rotate window CCW"        . evil-window-rotate-downwards)
   "s"         '("Split window across"      . +evil-window-split-across)
   "t"         '("Go to top window"         . evil-window-top-left)
   "w"         '("Next window"              . evil-window-next)
   "x"         '("Exchange windows"         . evil-window-exchange)
   "|"         '("Set window width"         . evil-window-set-width)
   "<left>"    '("Go to window left"        . evil-window-left)
   "<down>"    '("Go to window below"       . evil-window-down)
   "<up>"      '("Go to window above"       . evil-window-up)
   "<right>"   '("Go to window right"       . evil-window-right)))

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
  :general
  ('visual 'evil-surround-mode-map
	   "s" #'evil-surround-region
	   "S" #'evil-Surround-region)
  ('normal 'evil-surround-mode-map
	   "s" #'evil-surround-edit
	   "S" #'evil-Surround-edit)
  :custom
  (global-evil-surround-mode t))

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
  ;; ffap
  (ffap-bindings)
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
  (defun +literal-tab ()
    "I just wanna be puttin a tab here bro"
    (interactive)
    (insert-tab))

  (add-hook 'which-key-init-buffer-hook
	    (lambda () (setq display-line-numbers nil)))
  (add-hook 'prog-mode-hook #'hs-minor-mode))

(provide '+keymap)
;;; +keymap.el ends here
