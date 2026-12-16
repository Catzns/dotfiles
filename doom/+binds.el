;;; binds --- -*- lexical-binding: t; -*-

(defun +literal-tab-or-override (&rest args)
  "Insert a literal tab character unless an override on <backtab> exists."
  (interactive)
  (let* ((bt (kbd "<backtab>"))
         (override-major (local-key-binding bt))
         (override-minor (cdr (seq-find (lambda (m) (not (eq (cdr m) this-command)))
                                        (minor-mode-key-binding bt)))))
    (cond
     (override-minor (apply override-minor args))
     (override-major (apply override-major args))
     (t (insert-and-inherit "\t")))))


(use-package! which-key
  :defer t
  :custom
  (which-key-allow-imprecise-fit t)
  (which-key-idle-delay 0.2)
  (which-key-show-early-on-C-h t)
  (which-key-sort-order 'which-key-prefix-then-key-order-reverse)
  :config
  (append which-key-replacement-alist
          '((("[^1]$" . ".*digit-argument$") . t))))

(map!
 :map 'doom-leader-file-map
 "p" nil
 "P" nil
 "c" '("Find config file"          . doom/open-private-config)
 "e" '("Open project editorconfig" . editorconfig-find-current-editorconfig))

(use-package! evil
  :defer t
  :custom
  (evil-split-window-below t)
  (evil-vsplit-window-right t)
  (evil-want-minibuffer t)
  :config
  (add-to-list 'evil-insert-state-modes 'minibuffer-mode)
  (add-hook! '(magit-mode-hook)
    (evil-surround-mode -1))
  (defun +evil--always-search-forward (fn &rest args)
    "Advice added to evil-search to keep the directions of n and p consistent."
    (let ((isearch-forward t))
      (apply fn args)))
  (advice-add #'evil-search-next     :around #'+evil--always-search-forward)
  (advice-add #'evil-search-previous :around #'+evil--always-search-forward)

  (evil-define-motion +evil-dwim-end-of-line (count)
    "Use the correct end-of-line function based on the state of 'truncate-lines."
    :type inclusive
    (if truncate-lines
        (evil-end-of-line count)
      (evil-end-of-visual-line count)))
  (defun +evil-dwim-first-non-blank ()
    "Use the correct first-non-blank function based on the state of 'truncate-lines."
    (interactive)
    (if truncate-lines
        (evil-first-non-blank)
      (evil-first-non-blank-of-visual-line)))

  (defun +evil-visual-shift-left (beg end &optional count preserve-empty)
    "Indent less without leaving visual state."
    (interactive "r\np")
    (evil-shift-left beg end count preserve-empty)
    (evil-normal-state)
    (evil-visual-restore))
  (defun +evil-visual-shift-right (beg end &optional count preserve-empty)
    "Indent more without leaving visual state."
    (interactive "r\np")
    (evil-shift-right beg end count preserve-empty)
    (evil-normal-state)
    (evil-visual-restore))

  (defun +evil-window-action (wide narrow &optional count file)
    "Perform a generic action depending on whether window is WIDE or NARROW."
    (let ((width (window-pixel-width))
          (height (* (window-pixel-height) (if (display-graphic-p) 1 2.5))))
      (if (< height width)
          (funcall wide count file)
        (funcall narrow count file))))
  (evil-define-motion +evil-window-split-straight (&optional count file)
    "Split the current window along its minor side."
    (+evil-window-action #'evil-window-split #'evil-window-vsplit count file))
  (evil-define-motion +evil-window-split-across (&optional count file)
    "Split the current window along its major side."
    (+evil-window-action #'evil-window-vsplit #'evil-window-split count file))
  (evil-define-motion +evil-window-new-straight (&optional count file)
    "Split the current window and create a new buffer along its minor side."
    (+evil-window-action #'evil-window-new #'evil-window-vnew count file))
  (evil-define-motion +evil-window-new-across (&optional count file)
    "Split the current window and create a new buffer along its major side."
    (+evil-window-action #'evil-window-vnew #'evil-window-new count file))

  (map!
   :m "j" #'evil-next-visual-line
   :m "k" #'evil-previous-visual-line
   :m "H" #'+evil-dwim-first-non-blank
   :m "L" #'+evil-dwim-end-of-line
   :n "U"         #'evil-redo
   :n "M-o" #'+evil/insert-newline-below
   :n "M-O" #'+evil/insert-newline-above
   :v "<"         #'+evil-visual-shift-left
   :v ">"         #'+evil-visual-shift-right
   :i "<backtab>" #'+literal-tab-or-override
   :n "<escape>"  #'doom/escape
   :map minibuffer-mode-map
   :n "<escape>" #'doom/escape)


  (map! :after evil-surround
        :map evil-surround-mode-map
        :n "gs" nil
        :n "gS" nil
        :v "S" nil
        :v "gS" nil
        :n "s" #'evil-surround-edit
        :n "S" #'evil-Surround-edit
        :v "s" #'evil-surround-region
        :v "S" #'evil-Surround-region))

;; I don't like lispy special mode, so I'm forgoing DOOM's module and configuring it myself
(use-package! lispyville
  :when (modulep! :editor evil)
  :hook ((lisp-mode . lispyville-mode)
         (emacs-lisp-mode . lispyville-mode)
         (ielm-mode . lispyville-mode)
         (scheme-mode . lispyville-mode)
         (racket-mode . lispyville-mode)
         (hy-mode . lispyville-mode)
         (lfe-mode . lispyville-mode)
         (dune-mode . lispyville-mode)
         (clojure-mode . lispyville-mode)
         (clojure-ts-mode . lispyville-mode)
         (fennel-mode . lispyville-mode))
  :custom
  (lispy-close-quotes-at-end-p t)
  (lispyville-key-theme
   '((operators normal)
     c-w c-u
     text-objects
     (atom-movement t)
     additional
     additional-motions
     additional-insert
     commentary
     slurp/barf-cp))
  :config
  ;; No idea why the key-theme doesn't cover this but hey whatever
  (map!
   :map lispyville-mode-map
   :n "[" #'lispyville-previous-opening
   :n "]" #'lispyville-next-closing))

(map!
 :map help-map
 "'"      nil
 "?"      nil
 "4"      nil
 "g"      nil
 "n"      nil
 "q"      nil
 "t"      nil
 "u"      nil
 "E"      nil
 "H"      nil
 "K"      nil
 "L"      nil
 "W"      nil
 "<f1>"   nil
 "C-\\"   nil
 "C-a"    nil
 "C-c"    nil
 "C-d"    nil
 "C-e"    nil
 "C-f"    nil
 "C-k"    nil
 "C-l"    nil
 "C-n"    nil
 "C-o"    nil
 "C-p"    nil
 "C-q"    nil
 "C-s"    nil
 "C-t"    nil
 "C-w"    nil
 "<help>" nil
 "<RET>" '("Emacs manual"       . info-emacs-manual)
 "'" '("Describe character"     . doom/describe-char)
 "." '("Display local help"     . display-local-help)
 "a" '("Apropos symbol"         . apropos)
 "c" '("Name keychord"          . describe-key-briefly)
 "e" '("Display echo area"      . view-echo-area-messages)
 "f" '("Describe lisp function" . helpful-callable)
 "h" '("Display DOOM docs"      . doom/help)
 "i" '("Display info manuals"   . info)
 "k" '("Describe keychord"      . helpful-key)
 "l" '("Display key history"    . view-lossage)
 "m" '("Describe modes"         . describe-mode)
 "o" '("Describe lisp symbol"   . helpful-symbol)
 "p" '("Describe package"       . doom/describe-package)
 "s" '("Find symbol"            . info-lookup-symbol)
 "v" '("Describe lisp variable" . helpful-variable)
 "x" '("Describe command"       . helpful-command)
 "R" '("Find manual"            . info-display-manual)
 "A" '("Apropos documentation"  . apropos-documentation)
 "C" '("Keychord on command"    . where-is)
 "F" '("Describe face"          . describe-face)
 "H" '("Help for help"          . help-for-help)
 "I" '("Apropos manuals"        . info-apropos)
 "M" '("Describe active mode"   . doom/describe-active-minor-mode)
 "P" '("Describe library"       . find-library)
 "S" '("Find shortdoc"          . shortdoc)
 "T" '("Toggle profiler"        . doom/toggle-profiler)
 "V" '("Describe customizable"  . doom/describe-option)
 (:when (modulep! :tools lookup) "O" '("Search online" . +lookup/online))
 (:when (modulep! :config default) "w" '("Look up WoMan page" . +default/man-or-woman))
 (:prefix ("r" . "reload")
          "d" '("Reload documentation"  . doom/reload-docs)
          "e" '("Reload environment"    . doom/reload-env)
          "f" '("Reload fonts"          . doom/reload-font)
          "p" '("Reload packages"       . doom/reload-packages)
          "r" '("Rebuild configuration" . doom/reload)
          "t" '("Reload theme"          . doom/reload-theme))
 (:prefix ("b" . "binding")
          "b" '("Look up binding"             . embark-bindings)
          "f" '("Display mode keymap"         . which-key-show-full-keymap)
          "i" '("Display active minor keymap" . which-key-show-minor-mode-keymap)
          "m" '("Display active major keymap" . which-key-show-major-mode)
          "t" '("Display top level keymap"    . which-key-show-top-level))
 (:prefix ("d" . "doom")
          "a" '("Describe autodef"     . doom/describe-autodef)
          "b" '("Report bug"           . doom/report-bug)
          "c" '("Find config file"     . doom/open-private-config)
          "d" '("Toggle debug mode"    . doom-debug-mode)
          "f" '("Find DOOM doc page"   . doom/docs-find-file)
          "h" '("Display DOOM docs"    . doom/docs)
          "i" '("DOOM info"            . doom/info)
          "l" '("Find in load path"    . doom/help-search-load-path)
          "m" '("Describe module"      . doom/describe-module)
          "t" '("Table of contents"    . doom/docs-headings)
          "v" '("Display version"      . doom/version)
          "x" '("Execute in sandbox"   . doom/sandbox)
          "L" '("Find loaded files"    . doom/help-search-loaded-files)
          "M" '("Module documentation" . doom/docs-module)
          "S" '("Search DOOM docs"     . doom/docs-search))
 (:prefix ("dp" . "packages")
          "c" '("Find package config"   . doom/help-package-config)
          "h" '("Open package homepage" . doom/help-package-homepage)
          "p" '("Describe package"      . doom/describe-package)))

(map!
 :when (modulep! :editor evil)
 :map evil-window-map
 "C-h"       nil
 "C-j"       nil
 "C-k"       nil
 "C-l"       nil
 ":"         nil
 "S"         nil
 "V"         nil
 "d"         nil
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
 "C-u"       nil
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
 "u"         '("Undo layout change"       . winner-undo)
 "w"         '("Next window"              . evil-window-next)
 "x"         '("Exchange windows"         . evil-window-exchange)
 "|"         '("Set window width"         . evil-window-set-width)
 "<left>"    '("Go to window left"        . evil-window-left)
 "<down>"    '("Go to window below"       . evil-window-down)
 "<up>"      '("Go to window above"       . evil-window-up)
 "<right>"   '("Go to window right"       . evil-window-right)
 (:prefix ("m" . "maximize")
          "m" '("Maximize window" . doom/window-maximize-buffer)
          "h" '("Maximize horizontally" . doom/window-maximize-horizontally)
          "v" '("Maximize vertically" . doom/window-maximize-vertically)))

(use-package which-key
  :defer t
  :config
  (doom-reset-which-key-replacements-h)
  (dolist (key
           `((("[^1]$" . ".*digit-argument$") . t)
             ((,(format "\\`%s\\'" doom-localleader-key) . nil) . (nil . "mode"))
             ((nil) . doom-which-key-truncate-prefixes)))
    (add-to-list 'which-key-replacement-alist key)))

;;; +binds.el ends here
