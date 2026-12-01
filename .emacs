;; ===== BUILT-IN PACKAGES THAT MUST BE LOADED EARLY =====

(require 'package)
(require 'epa)
(require 'ansi-color)

;; ===== BUILT-IN PACKAGES THAT MUST BE LOADED EARLY =====




;; ===== PATHS =====

(setq custom-file "~/.emacs.custom.el"
      local-dir "~/.emacs.local")

;; ===== PATHS =====




;; ===== CHANGE SETTINGS =====

;; (setq split-window-preferred-direction 'vertical
;;       ;; 41 lines -> split top and bottom
;;       ;; 39 lines -> split left and right
;;       split-height-threshold 40
;;       ;; 161 columns -> split left and right
;;       ;; 159 columns -> split top and bottom
;;       split-width-threshold 160)

(unless (file-exists-p custom-file)
  (write-region "" nil custom-file))

(add-to-list 'load-path local-dir)

(defalias 'yes-or-no-p 'y-or-n-p) ;; also support <space> for y

(setq confirm-kill-emacs 'y-or-n-p)

(advice-add #'display-startup-echo-area-message :override #'ignore)

(setq initial-scratch-message "HELLO, SAILOR!\n\n")
(setq initial-major-mode 'fundamental-mode)

(setq warning-minimum-level :error)

(add-hook 'before-save-hook 'delete-trailing-whitespace)

;; close the buffer without question if it holds the process
(remove-hook 'kill-buffer-query-functions
             'process-kill-buffer-query-function)

;; without asking, follow the symlinks in the version control systems
(setq vc-follow-symlinks t)

;; dired
(setq insert-directory-program "gls")  ;; for macos (need coreutils)
(setq dired-kill-when-opening-new-dired-buffer t
      dired-listing-switches "-alh"
      dired-mouse-drag-files t)
(setq-default dired-dwim-target t)

;; default mode in M-x re-builder
(setq reb-re-syntax 'string)

;; repos
(setq package-archives '(("gnu" . "https://mirrors.ustc.edu.cn/elpa/gnu/")
                         ("melpa" . "https://mirrors.ustc.edu.cn/elpa/melpa/")
                         ("nongnu" . "https://mirrors.ustc.edu.cn/elpa/nongnu/")))

;; (add-to-list 'package-archives
;;              '("melpa" . "https://melpa.org/packages/") t)

(package-initialize)

(set-face-attribute 'default nil
                    :family "Menlo"
                    :height 150)

(global-hl-line-mode t)

(setq-default tab-width 4
              compilation-scroll-output t)

;; Turning off inertial scrolling (macOS)
(setq ns-use-mwheel-momentum nil)

;; so that the ediff control window is not in a separate frame
(setq ediff-window-setup-function 'ediff-setup-windows-plain)

;; EPA (GPG) settings
(setq epa-pinentry-mode 'loopback)
(setq epa-replace-original-text t)

(column-number-mode 1)

;; save positions in buffer on exit (limit: 400 by default (check save-place-limit var))
(save-place-mode 1)
;; save minibuffer history on exit (limit: 100 by default (check history-length var))
(savehist-mode 1)

;; emacs will reload the file if it is modified from the outside
(global-auto-revert-mode t)

(put 'upcase-region 'disabled nil)
(put 'downcase-region 'disabled nil)

;; relative lines numbers
(setq display-line-numbers-type 'relative)
(global-display-line-numbers-mode)

;; Carriage motion can move output before compilation-filter-start.
;; Keep a marker so ANSI sequences on rewritten progress lines are processed.
(defvar-local my/compilation-output-end nil)

(defun my/ansi-color-compilation-filter ()
  "Handle ANSI output even when carriage motion rewrites earlier text."
  (let ((compilation-filter-start
         (min compilation-filter-start
              (if (and (markerp my/compilation-output-end)
                       (marker-buffer my/compilation-output-end))
                  (marker-position my/compilation-output-end)
                compilation-filter-start))))
    (ansi-color-compilation-filter)
    (setq my/compilation-output-end (copy-marker (point)))))

(setq ansi-color-for-compilation-mode t)
(add-hook 'compilation-filter-hook #'my/ansi-color-compilation-filter)

(setq magit-process-apply-ansi-colors 'filter)

;; Move +/- indicators to the fringe for cleaner diffs
(setq diff-font-lock-prettify t)

;; never insert tabs. only spaces. hate tabs.
(setq-default indent-tabs-mode nil)

;; disable menu etc.
(tool-bar-mode 0)
(menu-bar-mode 0)
(scroll-bar-mode 0)

;; disable backup files
(setq make-backup-files nil
      auto-save-default nil
      create-lockfiles nil)

;; enable auto save original files
(setq auto-save-visited-interval 5)
(auto-save-visited-mode 1)

;; disable emacs hello-screen on startup
(setq inhibit-startup-screen t)

(setq mouse-wheel-progressive-speed nil
      mouse-wheel-scroll-amount '(3))

(setq use-dialog-box nil
      use-file-dialog nil)

(global-eldoc-mode -1)

;; disable C-g ring-bell
(setq ring-bell-function 'ignore)

(put 'narrow-to-region 'disabled nil)

(global-unset-key (kbd "M-<drag-mouse-1>"))
(global-unset-key (kbd "M-<down-mouse-1>"))
(global-unset-key (kbd "M-<mouse-1>"))
(global-unset-key (kbd "M-<mouse-2>"))
(global-unset-key (kbd "M-<mouse-3>"))

(global-unset-key (kbd "C-<down-mouse-1>"))
(global-unset-key (kbd "C-<down-mouse-3>"))

;; ===== CHANGE SETTINGS =====




;; ===== PLUGINS =====

;; deadgrep

(use-package deadgrep
  :ensure t
  :config
  (setq deadgrep-max-buffers 1)
  (setq-default deadgrep--search-type 'regexp)
  (setq-default deadgrep--context '(5 . 5))
  :bind (("C-c g" . deadgrep)))

;; expand region

(use-package expand-region
  :ensure t
  :bind (("C-=" . er/expand-region)
         ("C--" . er/contract-region)))

;; colortheme

(use-package ef-themes
  :ensure t
  :config
  (load-theme 'ef-dream t))

;; (use-package zenburn-theme
;;   :ensure t
;;   :config
;;   (load-theme 'zenburn t))

;; vertical completion UI

(use-package vertico
  :ensure t
  :config
  (vertico-mode 1)
  (setq vertico-preselect 'prompt)
  (setq vertico-count 20))

;; hints on the right

(use-package marginalia
  :ensure t
  :config
  (marginalia-mode 1))

;; smart search

(use-package orderless
  :ensure t
  :config
  ;; use orderless unless otherwise specified
  (setq completion-styles '(orderless)
        ;; disable default completion rules
        completion-category-defaults nil
        ;; so, only orderless will be used

        ;; fzf-like search
        orderless-matching-styles '(orderless-flex)
        ;; smart case-insensitive search
        orderless-smart-case t
        ;; no use separators (search the entire row)
        orderless-component-separator nil))

;; move text

(require 'move-text)
(move-text-default-bindings)

;; avy jump

(use-package avy
  :ensure t
  :config
  (global-set-key (kbd "M-o") 'avy-goto-char-2))

;; magit

(use-package magit
  :ensure t
  :config
  (setq magit-auto-revert-mode nil)
  (setq magit-delete-by-moving-to-trash nil)

  (remove-hook 'git-commit-setup-hook 'git-commit-turn-on-auto-fill)

  (defun my/magit-copy-section ()
    (interactive)
    (if (use-region-p)
        (kill-ring-save (region-beginning) (region-end))
      (when-let* ((section (magit-current-section))
                  (beg (oref section start))
                  (end (oref section end)))
        (deactivate-mark)
        (kill-ring-save beg end)
        (message "Magit section copied"))))

  :bind (("C-c m" . magit-status)
         (:map magit-mode-map
               ("M-w" . my/magit-copy-section))))

;; emado

(require 'emado)
(emado-default-bindings)

;; multiple cursors

(use-package multiple-cursors
  :ensure t
  :bind (("C-c s" . mc/edit-lines)
         ("C->"   . mc/mark-next-like-this)
         ("C-<"   . mc/mark-previous-like-this)
         ("C-c a" . mc/mark-all-like-this)
         ("C-}"   . mc/skip-to-next-like-this)
         ("C-{"   . mc/skip-to-previous-like-this))
  :init
  (setq mc/always-run-for-all t)
  (setq mc/cmds-to-run-once nil))

;; GCMH - the Garbage Collector Magic Hack

(use-package gcmh
  :ensure t
  :init
  (setq gcmh-idle-delay 5
        gcmh-high-cons-threshold (* 100 1024 1024)) ;; 100 mb
  :hook (emacs-startup-hook . gcmh-mode))

;; russian keyboard shortcuts support

(use-package reverse-im
  :ensure t
  :custom
  (reverse-im-input-methods '("russian-computer"))
  :config
  (reverse-im-mode t))

;; ===== PLUGINS =====




;; ===== SOME USEFUL STUFF =====

(defun my/dired-home ()
  "Open dired in home directory."
  (interactive)
  (dired "~/"))

(defun my/occur-all-buffers ()
  "Search across all open buffers."
  (interactive)
  (let* ((regexp (read-regexp "Search in all buffers: "))
         (buffers (seq-filter
                   (lambda (buf)
                     (and (buffer-live-p buf)
                          (not (string-prefix-p " " (buffer-name buf)))))
                   (buffer-list))))
    (if buffers
        (multi-occur buffers regexp)
      (message "No buffers to search"))))

(defun my/nuke-everything ()
  "Kill all buffers without confirmation and switch to *scratch*.
Modified buffers will be killed WITHOUT saving. Use with caution."
  (interactive)
  (mapc (lambda (buf)
          (with-current-buffer buf
            (set-buffer-modified-p nil)
            (kill-buffer buf)))
        (buffer-list))
  (switch-to-buffer "*scratch*")
  (message "Everything nuked. Just you and *scratch* now"))

(defun my/duplicate-line (&optional n)
  "Duplicate current line."
  (interactive "p")
  (let ((n (or n 1))
        (column (- (point) (point-at-bol)))
        (line (let ((s (thing-at-point 'line t)))
                (if s (string-remove-suffix "\n" s) ""))))
    (dotimes (i n)
      (move-end-of-line 1)
      (newline)
      (insert line)
      (move-beginning-of-line 1)
      (forward-char column))))

(defun my/epa-encrypt-region-symmetric (start end)
  "Encrypt region with symmetric GPG encryption."
  (interactive "r")
  (let* ((text (buffer-substring-no-properties start end))
         (context (epg-make-context 'OpenPGP)))
    (setf (epg-context-armor context) t)
    (let ((cipher (epg-encrypt-string context text nil nil nil)))
      (atomic-change-group
        (delete-region start end)
        (goto-char start)
        (insert (string-trim-right cipher "\n"))))))

(defun my/delete-char-no-newline (n)
  "Delete N characters, but never delete newline."
  (interactive "p")
  (if (and (not (eobp))
           (not (eq (char-after) ?\n)))
      (delete-char n)))

;; some binds

(global-set-key (kbd "C-c n") 'remember-notes)
(global-set-key (kbd "C-d") 'my/delete-char-no-newline)
(global-set-key (kbd "C-x C-d") 'dired) ;; it also C-x d
(global-set-key (kbd "C-x C-b") 'ibuffer)
(global-set-key (kbd "C-c p") 'compile)
(global-set-key (kbd "C-c c e") 'my/epa-encrypt-region-symmetric)
(global-set-key (kbd "C-c c d") 'epa-decrypt-region)
(global-set-key (kbd "C-c d") 'my/duplicate-line)
(windmove-default-keybindings) ;; switch between windows using shift+arrows

;; ===== SOME USEFUL STUFF =====




;; ===== LANGUAGES MODES =====

;; c mode (https://github.com/rexim/simpc-mode)

(require 'simpc-mode)
(add-to-list 'auto-mode-alist '("\\.[hc]\\(pp\\)?\\'" . simpc-mode))

(use-package clang-format
  :ensure t
  :hook (simpc-mode . clang-format-on-save-mode))

;; dockerfile

(use-package dockerfile-mode
  :ensure t)

;; go

(use-package go-mode
  :ensure t
  :hook (before-save . gofmt-before-save))

;; graphviz

(use-package graphviz-dot-mode
  :ensure t)

;; nim

(use-package nim-mode
  :ensure t)

;; rust

(use-package rust-mode
  :ensure t)

;; lua

(use-package lua-mode
  :ensure t)

;; typescript, tsx, jsx
;; you need also `M-x jtsx-install-treesit-language`

(use-package jtsx
  :ensure t
  :mode (("\\.ts\\'" . jtsx-typescript-mode)
         ("\\.tsx\\'" . jtsx-tsx-mode)
         ("\\.jsx\\'" . jtsx-jsx-mode)))

;; markdown

(use-package markdown-mode
  :ensure t
  :mode (("\\.md\\'" . markdown-mode)
         ("\\.markdown\\'" . markdown-mode)))

;; bison/flex

(use-package bison-mode
  :ensure t
  :mode (("\\.y\\'"  . bison-mode)
         ("\\.yy\\'" . bison-mode)
         ("\\.l\\'"  . flex-mode)
         ("\\.ll\\'" . flex-mode)))

;; kotlin

(use-package kotlin-mode
  :ensure t
  :mode (("\\.kt\\'" . kotlin-mode)
         ("\\.kts\\'" . kotlin-mode)))

;; meson

(use-package meson-mode
  :ensure t)

;; cmake

(use-package cmake-mode
  :ensure t)

;; yaml

(use-package yaml-mode
  :ensure t)

;; php

(use-package php-mode
  :ensure t)

;; ===== LANGUAGES MODES =====




;; ===== OTHER =====

;; https://emacs.stackexchange.com/questions/82010/why-is-emacs-recompiling-some-packages-on-every-startup
(use-package comp-run
  :ensure nil
  :config
  (push "loaddefs.el.gz" native-comp-jit-compilation-deny-list))

(load-file custom-file)

;; ===== OTHER =====
