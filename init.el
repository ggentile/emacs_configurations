;;; init.el --- Terminal-only Emacs Configuration for Software Development
;;; Commentary:
;; Optimized for Debian Linux, terminal usage (TTY/SSH/tmux)
;; Focus: syntax highlighting, LSP, Python/JS/Go/C/C++

;;; Code:

;;==============================================================================
;; EARLY INITIALIZATION & PERFORMANCE
;;==============================================================================

;; Increase garbage collection threshold during startup
(setq gc-cons-threshold most-positive-fixnum)

;; Restore it after startup
(add-hook 'emacs-startup-hook
          (lambda ()
            (setq gc-cons-threshold (* 2 1024 1024)))) ; 2MB

;; Disable unnecessary UI elements early
(setq inhibit-startup-screen t
      inhibit-startup-message t
      inhibit-startup-echo-area-message t)

(menu-bar-mode -1)
(when (fboundp 'tool-bar-mode) (tool-bar-mode -1))
(when (fboundp 'scroll-bar-mode) (scroll-bar-mode -1))

;;==============================================================================
;; PACKAGE MANAGEMENT
;;==============================================================================

(require 'package)
(setq package-archives
      '(("melpa" . "https://melpa.org/packages/")
        ("gnu" . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")))

(package-initialize)

;; Bootstrap use-package
(unless (package-installed-p 'use-package)
  (package-refresh-contents)
  (package-install 'use-package))

(require 'use-package)
(setq use-package-always-ensure t)

;;==============================================================================
;; BASIC EDITOR SETTINGS
;;==============================================================================

;; Encoding
(prefer-coding-system 'utf-8)
(set-default-coding-systems 'utf-8)
(set-terminal-coding-system 'utf-8)
(set-keyboard-coding-system 'utf-8)

;; Indentation
(setq-default indent-tabs-mode nil
              tab-width 4
              standard-indent 4)

;; Line numbers (terminal-friendly)
(global-display-line-numbers-mode 1)
(setq display-line-numbers-type 'relative)

;; Highlight current line
(global-hl-line-mode 1)

;; Show matching parentheses
(show-paren-mode 1)
(setq show-paren-delay 0)

;; Column number in modeline
(column-number-mode 1)

;; Better scrolling
(setq scroll-margin 3
      scroll-conservatively 100000
      scroll-preserve-screen-position 1)

;; Disable backups and auto-save in current directory
(setq make-backup-files nil
      auto-save-default nil
      create-lockfiles nil)

;; Recent files
(recentf-mode 1)
(setq recentf-max-saved-items 100)

;; Save minibuffer history
(savehist-mode 1)

;; Remember cursor position
(save-place-mode 1)

;; Auto-refresh buffers when files change
(global-auto-revert-mode 1)

;; Whitespace visibility
(use-package whitespace
  :hook (prog-mode . whitespace-mode)
  :config
  (setq whitespace-style '(face trailing tabs tab-mark))
  (setq whitespace-display-mappings
        '((tab-mark 9 [8594 9] [92 9]))))

;;==============================================================================
;; TERMINAL COLOR SUPPORT
;;==============================================================================

;; Enable true color support if terminal supports it
(unless (display-graphic-p)
  (if (getenv "COLORTERM")
      (setq-default display-color-cells #xFFFFFF)))

;;==============================================================================
;; COLOR THEME (Terminal-optimized)
;;==============================================================================

(use-package doom-themes
  :config
  (setq doom-themes-enable-bold t
        doom-themes-enable-italic t)
  (load-theme 'doom-molokai t)
  ;; Enable custom neotree theme (if using neotree)
  (doom-themes-neotree-config)
  (doom-themes-org-config))

;;==============================================================================
;; MODELINE (Clean and informative)
;;==============================================================================

(use-package doom-modeline
  :init (doom-modeline-mode 1)
  :config
  (setq doom-modeline-height 25
        doom-modeline-bar-width 3
        doom-modeline-icon nil  ; No icons in terminal
        doom-modeline-buffer-file-name-style 'truncate-upto-project
        doom-modeline-vcs-max-length 20))

;;==============================================================================
;; COMPLETION FRAMEWORK (Vertico + Orderless + Marginalia)
;;==============================================================================

(use-package vertico
  :init
  (vertico-mode)
  :config
  (setq vertico-cycle t))

(use-package orderless
  :config
  (setq completion-styles '(orderless basic)
        completion-category-defaults nil
        completion-category-overrides '((file (styles partial-completion)))))

(use-package marginalia
  :init
  (marginalia-mode))

(use-package consult
  :bind (("C-x b" . consult-buffer)
         ("C-x 4 b" . consult-buffer-other-window)
         ("C-x r b" . consult-bookmark)
         ("M-g g" . consult-goto-line)
         ("M-s g" . consult-ripgrep)
         ("M-s l" . consult-line)))

;;==============================================================================
;; WHICH-KEY (Show keybinding hints)
;;==============================================================================

(use-package which-key
  :config
  (which-key-mode)
  (setq which-key-idle-delay 0.5))

;;==============================================================================
;; PROJECT MANAGEMENT
;;==============================================================================

(use-package projectile
  :bind-keymap
  ("C-c p" . projectile-command-map)
  :config
  (projectile-mode +1)
  (setq projectile-completion-system 'default
        projectile-enable-caching t
        projectile-indexing-method 'alien))

;;==============================================================================
;; TREE-SITTER (Enhanced Syntax Highlighting)
;;==============================================================================

(use-package tree-sitter
  :config
  (global-tree-sitter-mode)
  (add-hook 'tree-sitter-after-on-hook #'tree-sitter-hl-mode))

(use-package tree-sitter-langs
  :after tree-sitter)

;;==============================================================================
;; LSP MODE (Language Server Protocol)
;;==============================================================================

(use-package lsp-mode
  :commands (lsp lsp-deferred)
  :init
  (setq lsp-keymap-prefix "C-c l")
  :config
  ;; Performance optimizations
  (setq lsp-idle-delay 0.5
        lsp-log-io nil
        lsp-enable-file-watchers nil
        lsp-enable-folding nil
        lsp-enable-snippet nil
        lsp-enable-symbol-highlighting t
        lsp-headerline-breadcrumb-enable nil
        lsp-modeline-code-actions-enable nil
        lsp-modeline-diagnostics-enable t
        lsp-signature-auto-activate nil
        lsp-completion-provider :capf)
  
  ;; Disable GUI elements
  (setq lsp-ui-doc-enable nil
        lsp-ui-sideline-enable nil))

(use-package lsp-ui
  :commands lsp-ui-mode
  :config
  (setq lsp-ui-doc-enable nil  ; No popups in terminal
        lsp-ui-sideline-enable t
        lsp-ui-sideline-show-hover nil
        lsp-ui-sideline-show-diagnostics t))

;;==============================================================================
;; COMPANY (Autocompletion)
;;==============================================================================

(use-package company
  :hook (prog-mode . company-mode)
  :config
  (setq company-minimum-prefix-length 2
        company-idle-delay 0.2
        company-tooltip-align-annotations t
        company-frontends '(company-pseudo-tooltip-frontend
                           company-echo-metadata-frontend))
  :bind (:map company-active-map
              ("C-n" . company-select-next)
              ("C-p" . company-select-previous)
              ("<tab>" . company-complete-selection)))

;;==============================================================================
;; FLYCHECK (Syntax Checking)
;;==============================================================================

(use-package flycheck
  :init (global-flycheck-mode)
  :config
  (setq flycheck-check-syntax-automatically '(save mode-enabled)
        flycheck-display-errors-delay 0.5))

;;==============================================================================
;; MAGIT (Git Integration)
;;==============================================================================

(use-package magit
  :bind ("C-x g" . magit-status)
  :config
  (setq magit-display-buffer-function #'magit-display-buffer-same-window-except-diff-v1))

(use-package diff-hl
  :config
  (global-diff-hl-mode)
  (add-hook 'magit-pre-refresh-hook 'diff-hl-magit-pre-refresh)
  (add-hook 'magit-post-refresh-hook 'diff-hl-magit-post-refresh))

;;==============================================================================
;; PYTHON
;;==============================================================================

(use-package python-mode
  :mode "\\.py\\'"
  :hook ((python-mode . lsp-deferred)
         (python-mode . tree-sitter-mode))
  :config
  (setq python-indent-offset 4
        python-shell-interpreter "python3"))

;; Python formatting with black
(use-package python-black
  :after python-mode
  :hook (python-mode . python-black-on-save-mode-enable-dwim))

;; Python virtual environment support
(use-package pyvenv
  :config
  (pyvenv-mode 1))

;;==============================================================================
;; JAVASCRIPT / TYPESCRIPT
;;==============================================================================

(use-package js2-mode
  :mode "\\.js\\'"
  :hook ((js2-mode . lsp-deferred)
         (js2-mode . tree-sitter-mode))
  :config
  (setq js2-basic-offset 2
        js-indent-level 2))

(use-package typescript-mode
  :mode "\\.ts\\'"
  :hook ((typescript-mode . lsp-deferred)
         (typescript-mode . tree-sitter-mode))
  :config
  (setq typescript-indent-level 2))

;; JSON mode
(use-package json-mode
  :mode "\\.json\\'")

;; Prettier formatting
(use-package prettier-js
  :hook ((js2-mode . prettier-js-mode)
         (typescript-mode . prettier-js-mode)))

;;==============================================================================
;; GO
;;==============================================================================

(use-package go-mode
  :mode "\\.go\\'"
  :hook ((go-mode . lsp-deferred)
         (go-mode . tree-sitter-mode)
         (before-save . gofmt-before-save))
  :config
  (setq gofmt-command "gofmt"))

;;==============================================================================
;; C / C++
;;==============================================================================

(use-package cc-mode
  :ensure nil
  :hook ((c-mode . lsp-deferred)
         (c++-mode . lsp-deferred)
         (c-mode . tree-sitter-mode)
         (c++-mode . tree-sitter-mode))
  :config
  (setq c-basic-offset 4
        c-default-style "linux"))

;; clang-format integration
(use-package clang-format
  :bind (:map c-mode-base-map
              ("C-c f" . clang-format-buffer)))

;;==============================================================================
;; HIGHLIGHT TODO/FIXME/NOTE
;;==============================================================================

(use-package hl-todo
  :hook (prog-mode . hl-todo-mode)
  :config
  (setq hl-todo-keyword-faces
        '(("TODO"   . "#FF6C6B")
          ("FIXME"  . "#FF6C6B")
          ("NOTE"   . "#98BE65")
          ("HACK"   . "#E5C07B")
          ("DEBUG"  . "#DA8548"))))

;;==============================================================================
;; MULTIPLE CURSORS
;;==============================================================================

(use-package multiple-cursors
  :bind (("C->" . mc/mark-next-like-this)
         ("C-<" . mc/mark-previous-like-this)
         ("C-c C-<" . mc/mark-all-like-this)))

;;==============================================================================
;; UNDO TREE
;;==============================================================================

(use-package undo-tree
  :config
  (global-undo-tree-mode)
  (setq undo-tree-visualizer-timestamps t
        undo-tree-visualizer-diff t))

;;==============================================================================
;; YASNIPPET (Code snippets)
;;==============================================================================

(use-package yasnippet
  :config
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :after yasnippet)

;;==============================================================================
;; RIPGREP INTEGRATION
;;==============================================================================

(use-package rg
  :config
  (rg-enable-default-bindings))

;;==============================================================================
;; CUSTOM KEYBINDINGS
;;==============================================================================

;; Better window navigation
(global-set-key (kbd "C-c <left>")  'windmove-left)
(global-set-key (kbd "C-c <right>") 'windmove-right)
(global-set-key (kbd "C-c <up>")    'windmove-up)
(global-set-key (kbd "C-c <down>")  'windmove-down)

;; Quick buffer switching
(global-set-key (kbd "C-x C-b") 'ibuffer)

;; Comment/uncomment region
(global-set-key (kbd "C-c ;") 'comment-or-uncomment-region)

;;==============================================================================
;; FINAL SETUP
;;==============================================================================

;; Custom file (keep customization separate)
(setq custom-file (expand-file-name "custom.el" user-emacs-directory))
(when (file-exists-p custom-file)
  (load custom-file))

;; Display startup time
(add-hook 'emacs-startup-hook
          (lambda ()
            (message "Emacs loaded in %s with %d garbage collections."
                     (format "%.2f seconds"
                             (float-time
                              (time-subtract after-init-time before-init-time)))
                     gcs-done)))

(provide 'init)
;;; init.el ends here
