;;; -*- lexical-binding: t; -*-
;; Briefly highlights the cursor line after jumps, window changes and recentering so
;; you can find the cursor again. Maintained replacement for beacon.
;; https://github.com/protesilaos/pulsar
(use-package pulsar
  :config
  (pulsar-global-mode 1))

;; Format the buffer on save, asynchronously and without moving point. Enabled per mode
;; (Python) so it does not double up with rustfmt on save.
;; The formatter itself (ruff) must be installed on the system.
;; https://github.com/radian-software/apheleia
(use-package apheleia
  :commands apheleia-mode
  :config
  ;; js2-mode is not derived from js-mode, so apheleia does not know it.
  (add-to-list 'apheleia-mode-alist '(js2-mode . prettier-javascript)))

;; Company is a text completion framework for Emacs. The name stands for "complete anything".
;; It uses pluggable back-ends and front-ends to retrieve and display completion candidates.
;; https://company-mode.github.io/
(use-package company
  :custom
  (company-idle-delay 0.5) ;; how long to wait until popup
  ;; (company-begin-commands nil) ;; uncomment to disable popup
  :config
  (add-hook 'after-init-hook 'global-company-mode))



;; Terminal emulator used by claude-code-ide as its backend.
;; Compiles a small C module on first install (cmake + libtool required).
;; https://github.com/akermu/emacs-libvterm
(use-package vterm)

;; Claude Code IDE integration via MCP — bidirectional bridge between
;; Claude Code CLI and Emacs (buffers, selection, LSP, project, diagnostics).
;; https://github.com/manzaltu/claude-code-ide.el
(use-package claude-code-ide
  :vc (:url "https://github.com/manzaltu/claude-code-ide.el"
       :rev :newest)
  :bind ("C-c c" . claude-code-ide-menu)
  :config
  (claude-code-ide-emacs-tools-setup))

;; An extensible emacs startup screen showing you what’s most important.
;; https://github.com/emacs-dashboard/emacs-dashboard
(use-package dashboard
  :init
  (setq initial-buffer-choice  (lambda () (get-buffer-create "*dashboard*"))
        dashboard-items         '((projects  . 7)
                                  (recents   . 10)
                                  (bookmarks . 7))
        dashboard-set-navigator     t
        dashboard-set-file-icons    t
        dashboard-set-heading-icons t
        dashboard-icon-type         'nerd-icons
        dashboard-startup-banner    'logo
        dashboard-week-agenda       nil)
  :config
  (dashboard-setup-startup-hook))

;; This file documents Ediff, a comprehensive visual interface to Unix diff and patch utilities.
;; https://www.gnu.org/software/emacs/manual/html_node/ediff/
(use-package ediff
  :ensure nil
  :config
  (setq ediff-window-setup-function        'ediff-setup-windows-plain)
  (setq ediff-split-window-function        'split-window-horizontally)
  (setq-default ediff-highlight-all-diffs  'nil)
  (setq ediff-diff-options "-w"))

;; Expreg grows the selection by syntax units, using Tree-sitter where a grammar
;; is available. Just keep pressing the key until it selects what you want.
;; https://github.com/casouri/expreg
(use-package expreg
  :bind (("C-="   . expreg-expand)
         ("C-S-=" . expreg-contract)))

;; Tree-sitter modes (built in). Emacs offers to build a missing grammar, which
;; needs git and a C compiler. Shell is left out on purpose, see lang-shell.el.
(use-package treesit
  :if (>= emacs-major-version 31) ; `treesit-enabled-modes' is new in 31
  :ensure nil
  :custom
  (treesit-auto-install-grammar 'ask)
  (treesit-enabled-modes '(java-ts-mode json-ts-mode python-ts-mode))
  :config
  ;; Where the json-mode package is still installed, it claims .json files.
  (add-to-list 'major-mode-remap-alist '(json-mode . json-ts-mode)))

;; Forge allows you to work with Git forges, currently Github and Gitlab, from the comfort
;; of Magit and Emacs.
;; https://magit.vc/manual/forge/
(use-package forge
  :after magit)

;; Flycheck is a modern on-the-fly syntax checking extension for GNU Emacs, intended as
;; replacement for the older Flymake extension which is part of GNU Emacs.
;; https://www.flycheck.org/en/latest/
(use-package flycheck)

;; Helm is an Emacs framework for incremental completions and narrowing selections. It
;; helps to rapidly complete file names, buffer names, or any other Emacs interactions
;; requiring selecting an item from a list of possible choices.
;; https://github.com/emacs-helm/helm
(use-package helm
  :config
  (helm-mode 1)
  (my-omarchy-helm-faces)
  (setq helm-split-window-inside-p      t
        helm-split-window-default-side  'below
        helm-input-idle-delay           0.01
        helm-ff-skip-boring-files       t)
  :bind (("M-x"     . helm-M-x)
         ("C-x C-f" . helm-find-files)
         ("C-x b"   . helm-mini)
         ("M-y"     . helm-show-kill-ring)
         ("C-c h"   . helm-command-prefix)
         :map helm-command-map
         (("a" . helm-projectile-rg)
          ("b" . helm-filtered-bookmarks)
          ("d" . helm-do-grep-ag)
          ;; ("g" . helm-projectile-grep)
          ("g" . helm-browse-project)
          ("i" . helm-semantic-or-imenu)
          ("k" . helm-show-kill-ring)
          ("m" . helm-mini)
          ("o" . helm-occur)
          ("r" . helm-resume)
          ;; ("s" . helm-swoop)
          ("v" . helm-projectile))
         :map helm-map
         ("<tab>" . helm-execute-persistent-action)
         ("C-z"   . helm-execute-persistent-action)))

;; helm-ag was removed from MELPA. helm's built-in helm-do-grep-ag (C-c h d)
;; uses ripgrep when it is installed (helm's default for
;; `helm-grep-ag-command'), falling back to ag. helm-projectile-rg (C-c h a)
;; needs ripgrep and has no ag fallback.

;; helm for git-grep(1), an incremental git-grep(1).
;; https://github.com/yasuyk/helm-git-grep
;;(use-package helm-git-grep)

;; Helm Git project manager.
;; https://github.com/emacs-helm/helm-ls-git
(use-package helm-ls-git)

;; This package provides alternative of the build-in lsp-mode xref-appropos which
;; provides as you type completion.
;; https://github.com/emacs-lsp/helm-lsp
(use-package helm-lsp
  :commands
  helm-lsp-workspace-symbol)

;; Helm UI for Projectile
;; https://github.com/bbatsov/helm-projectile
(use-package helm-projectile
  :config
  ;; Remaps projectile-switch-project (and friends) to their
  ;; helm-projectile equivalents on projectile-mode-map. Without this,
  ;; projectile-switch-project falls back to plain completing-read,
  ;; which helm-mode's advice mishandles (throws "Initial input should
  ;; be a string or nil").
  (helm-projectile-mode 1))

;; this package includes Emacs minor modes (iedit-mode and iedit-rectangle-mode)
;; based on a API library (iedit-lib) and allows you to edit one occurrence of some
;; text in a buffer (possibly narrowed) or region, and simultaneously have other
;; occurrences edited in the same way, with visual feedback as you type.
;; https://github.com/victorhge/iedit
(use-package iedit
  :bind
  ("C-s-;" . iedit-mode))

;; Client for Language Server Protocol (v3.14). lsp-mode aims to provide IDE-like
;; experience by providing optional integration with the most popular Emacs packages
;; like company, flycheck and projectile.
;; https://github.com/emacs-lsp/lsp-mode
(use-package lsp-mode
  :commands lsp
  :custom
  (lsp-enable-symbol-highlighting t)          ;; Symbol highlighting
  (lsp-headerline-breadcrumb-enable t)        ;; Headliner
  (lsp-idle-delay 0.6)                        ;; Debounce interval for after-change-functions.
  (lsp-lens-enable t)                         ;; Lenses
  (lsp-modeline-code-actions-enable t)        ;; Modeline code actions
  (lsp-signature-auto-activate nil)           ;; Signature help documentation
  (lsp-signature-render-documentation nil)    ;; Signature help documentation
  (lsp-eldoc-render-all t)                    ;; Display all info from document/onHover

  :bind (:map lsp-mode-map
         ("C-c l r" . lsp-rename)
         ("C-c l a" . lsp-execute-code-action)
         ("C-c l f" . lsp-format-buffer)
         ("C-c l d" . lsp-describe-thing-at-point)
         ("C-c l l" . lsp-ui-flycheck-list))

  :config
  (add-hook 'lsp-mode-hook #'lsp-ui-mode))

;; This package contains all the higher level UI modules of lsp-mode, like flycheck
;; support and code lenses.
;; https://github.com/emacs-lsp/lsp-ui/
(use-package lsp-ui
  :commands lsp-ui-mode
  :custom
  (lsp-ui-doc-enable t)                       ;; enable lsp-ui-doc
  (lsp-ui-doc-show-with-cursor nil)           ;; When non-nil, move the cursor over a
                                              ;; symbol to show the doc
  (lsp-ui-doc-show-with-mouse t)              ;; When non-nil, move the mouse pointer
                                              ;; over a symbol to show the doc
  (lsp-ui-peek-always-show t)
  (lsp-ui-sideline-show-hover t)
  (lsp-ui-sideline-show-code-actions t))

;; Magit is an interface to the version control system Git, implemented as an
;; Emacs package.
;; https://magit.vc/
(use-package magit
  :bind
  ("C-c m b" . magit-branch-and-checkout)
  ("C-c m c" . magit-commit)
  ("C-c m d" . magit-diff-unstaged)
  ("C-c m e" . magit-ediff-resolve)
  ("C-c m f" . magit-fetch)
  ("C-c m l" . magit-log-current)
  ("C-c m p" . magit-push)
  ("C-c m r" . magit-rebase-interactive)
  ("C-c m s" . magit-status)
  ("C-c m u" . magit-pull)
  ("C-c m x" . magit-checkout))

;; MoveText allows you to move the current line using M-up / M-down (or any other bindings you choose)
;; if a region is marked, it will move the region instead.
;; https://github.com/emacsfodder/move-text
(use-package move-text
  :init
  (move-text-default-bindings))

;; This Emacs package provides several commands to switch between various line
;; positions, like moving to the beginning/end of code, line or comment.
;; https://github.com/alezost/mwim.el
(use-package mwim
  :bind
  ("C-a"    . mwim-beginning)
  ("<home>" . mwim-beginning)
  ("C-e"    . mwim-end)
  ("<end>"  . mwim-end))

;; Org mode is for keeping notes, maintaining TODO lists, planning projects, and
;; authoring documents with a fast and effective plain-text system.
;; https://orgmode.org/
(use-package org
  :config
  (setq org-directory (expand-file-name "~/org/"))
  (make-directory org-directory t)
;; 	   org-todo-keywords       '((sequence "☛ TODO(t)" "|" "✔ DONE(d)")
;; 			    (sequence "⚑ WAITING(w)" "|")
;; 			    (sequence "|" "✘ CANCELED(c)")))
  :bind
  ("C-c o s" . org-store-link)
  ("C-c o a" . org-agenda)
  ("C-c o c" . org-capture))

;; This package implements a modern style for your Org buffers using font locking
;; and text properties. The package styles headlines, keywords, tables and source
;; blocks.
;; https://github.com/minad/org-modern
(use-package org-modern
  :hook ((org-mode . org-modern-mode)
         (org-agenda-finalize . org-modern-agenda)))

;; Org-roam is a plain-text knowledge management system. It brings some of Roam's more
;; powerful features into the Org-mode ecosystem.
;; https://github.com/org-roam/org-roam
(use-package org-roam
  :after org
  :init
  (setq org-roam-directory              (file-truename "~/org-roam-notes/")
	org-roam-completion-everywhere  t
	org-roam-capture-templates
	'(("p" "private" plain "%?" :target
           (file+head "private/%<%Y%m%d%H%M%S>-${slug}.org" "#+title: ${title}\n") :unnarrowed t)
          ("w" "work" plain "%?" :target
           (file+head "work/%<%Y%m%d%H%M%S>-${slug}.org"  "#+title: ${title}\n") :unnarrowed t))
	)
  :bind (("C-c r f" . org-roam-node-find)
	 ("C-c r g" . org-roam-graph)
	 ("C-c r l" . org-roam-buffer-toggle)
	 ("C-c r r" . org-roam-node-random)
	 :map org-mode-map
         (("C-c r a" . org-roam-alias-add)
	  ("C-c r c" . completion-at-point)
	  ("C-c r d" . org-roam-dailies-capture-today)
	  ("C-c r e" . org-roam-capture)
	  ("C-c r i" . org-roam-node-insert)
	  ("C-c r o" . org-id-get-create)
          ("C-c r t" . org-roam-tag-add)))
  :config
  (make-directory org-roam-directory t)
  (org-roam-db-autosync-mode))

;; org-projectile provides functions for the creation of org-mode TODOs that are
;; associated with projectile projects.
;; https://github.com/IvanMalison/org-projectile
(use-package org-projectile
  :config
  (org-projectile-per-project)
  (setq org-projectile-per-project-filepath "todo.org"
	org-agenda-files (append org-agenda-files (org-projectile-todo-files))))

;; This Emacs library provides a global mode which displays ugly form feed
;; characters as tidy horizontal rules.
;; https://github.com/purcell/page-break-lines
(use-package page-break-lines
  :config
  (global-page-break-lines-mode))

;; Projectile is a project interaction library for Emacs. Its goal is to provide
;; a nice set of features operating on a project level without introducing external
;; dependencies (when feasible).
;; https://github.com/bbatsov/projectile
(use-package projectile
  :config
  (setq projectile-known-projects-file  (expand-file-name "projectile-bookmarks.eld" temp-dir)
	;; `helm' was removed as a first-class value in projectile 3.x —
	;; it now behaves like `default'. Helm integration comes from
	;; helm-projectile-mode instead (see the helm-projectile use-package).
	projectile-completion-system    'default
	projectile-enable-caching       t
	projectile-project-search-path  '("~/src/" "~/tmp/"))

  (projectile-mode +1)
  :bind-keymap
  ("C-c p" . projectile-command-map))

;; Recentf is a minor mode that builds a list of recently opened files. This list
;; is is automatically saved across sessions on exiting Emacs - you can then access
;; this list through a command or the menu.
;; https://www.emacswiki.org/emacs/RecentFiles
(use-package recentf
  :ensure nil
  :config
  (setq recentf-save-file (expand-file-name "private/cache/recentf" user-emacs-directory))
  (recentf-mode 1))

;; Minor mode for Emacs that deals with parens pairs and tries to be smart about it.
;; https://github.com/Fuco1/smartparens
(use-package smartparens
  :config
  ;; Default pair definitions; the language layers only add their hooks.
  (require 'smartparens-config))

;; Emacs package that displays available keybindings in popup
;; https://github.com/justbur/emacs-which-key
(use-package which-key
  :ensure nil ; built in since Emacs 30
  :config
  (which-key-mode))

;; Simple major mode to edit YAML file for emacs
;; https://github.com/yoshiki/yaml-mode
(defun my-yaml-mode-setup ()
  "Indent new lines in YAML buffers."
  (local-set-key (kbd "RET") #'newline-and-indent))

(use-package yaml-mode
  :config
  (add-hook 'yaml-mode-hook #'my-yaml-mode-setup))

(provide 'base-extensions)
