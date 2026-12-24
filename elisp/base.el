;;; -*- lexical-binding: t; -*-
(require 'package)
;; Choose either melpa-stable or bleedinge-edge melpa
;(add-to-list 'package-archives '("melpa-stable" . "https://stable.melpa.org/packages/") t)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

;; Bypass package-vc overwrite prompts if the checkout already exists
(with-eval-after-load 'package-vc
  (defun my/package-vc--unpack-advice (orig-fun pkg-desc pkg-spec &optional rev)
    (pcase-let* ((name (package-desc-name pkg-desc))
                 (dirname (package-desc-full-name pkg-desc))
                 (pkg-dir (file-name-as-directory (expand-file-name dirname package-user-dir))))
      (if (file-directory-p pkg-dir)
          (progn
            (message "Package %s already exists at %s, skipping clone" name pkg-dir)
            (setf (package-desc-dir pkg-desc) pkg-dir)
            (package-vc--unpack-1 pkg-desc pkg-dir))
        (funcall orig-fun pkg-desc pkg-spec rev))))
  (advice-add 'package-vc--unpack :around #'my/package-vc--unpack-advice))

;; use-package to simplify the config file
(require 'use-package) ; built in since Emacs 29

(defconst private-dir (expand-file-name "private" user-emacs-directory))
(defconst temp-dir (format "%s/cache" private-dir)
  "Hostname-based elisp temp directories")
(make-directory temp-dir t)

;; Core settings
;; UTF-8 please
(set-charset-priority                     'unicode)
(setq locale-coding-system                'utf-8)   ; pretty
(set-terminal-coding-system               'utf-8)   ; pretty
(set-keyboard-coding-system               'utf-8)   ; pretty
(set-selection-coding-system              'utf-8)   ; please
(prefer-coding-system                     'utf-8)   ; with sugar on top
(setq default-process-coding-system       '(utf-8-unix . utf-8-unix))

;; Emacs customizations
(setq confirm-kill-emacs                  'y-or-n-p
      confirm-nonexistent-file-or-buffer  t
      save-interprogram-paste-before-kill t
      mouse-yank-at-point                 t
      require-final-newline               t
      visible-bell                        nil
      ring-bell-function                  'ignore
      custom-file                         (expand-file-name ".custom.el" user-emacs-directory)
      ;; http://ergoemacs.org/emacs/emacs_stop_cursor_enter_prompt.html
      minibuffer-prompt-properties
      '(read-only t cursor-intangible t face minibuffer-prompt)

      ;; Disable non selected window highlight
      cursor-in-non-selected-windows      nil
      highlight-nonselected-windows       nil
      ;; PATH
      exec-path                           (append exec-path '("/usr/local/bin/"))
      use-package-always-ensure           t
      inhibit-compacting-font-caches      t
      ;; automatically open sym-linked files
      vc-follow-symlinks                  t
      find-file-visit-truename            t)

;; Tools installed with mise (java, node, ...) are only on the PATH of an
;; interactive shell, not of an Emacs started as a daemon or from the launcher.
(let ((shims (expand-file-name "~/.local/share/mise/shims")))
  (when (file-directory-p shims)
    (add-to-list 'exec-path shims)
    (setenv "PATH" (concat shims path-separator (getenv "PATH")))))

;; Spaces, not tabs.
(setq-default indent-tabs-mode nil)

;; Load custom file
(load custom-file t)

;; Bookmarks
(setq bookmark-save-flag                  t
      bookmark-default-file               (concat temp-dir "/bookmarks"))

;; Save history
(savehist-mode 1)
(setq savehist-file                       (expand-file-name "savehist" user-emacs-directory)
      history-length                      1000
      history-delete-duplicates           t
      savehist-save-minibuffer-history    1)

;; Keep backups and auto-saves out of ~/.trash (where they look like deleted
;; files) and out of working trees (where they show up in `git status').
(defconst my-backup-dir (expand-file-name "backups/" user-emacs-directory))
(defconst my-auto-save-dir (expand-file-name "auto-saves/" user-emacs-directory))
(make-directory my-backup-dir t)
(make-directory my-auto-save-dir t)

;; Backups enabled, use nil to disable
(setq vc-make-backup-files                t
      create-lockfiles                    t
      backup-directory-alist              `(("." . ,my-backup-dir))
      auto-save-file-name-transforms      `((".*" ,my-auto-save-dir t))
      auto-save-list-file-prefix          (concat my-auto-save-dir ".saves-")
      make-backup-files                   t      ; backup of a file the first time it is saved.
      backup-by-copying                   t      ; don't clobber symlinks
      version-control                     t      ; version numbers for backup files
      delete-old-versions                 t      ; delete excess backup files silently
      delete-by-moving-to-trash           t
      kept-old-versions                   3      ; oldest versions to keep when a new numbered backup is made (default: 2)
      kept-new-versions                   3      ; newest versions to keep when a new numbered backup is made (default: 2)
      auto-save-default                   t      ; auto-save every buffer that visits a file
      auto-save-timeout                   20     ; number of seconds idle time before auto-save (default: 30)
      auto-save-interval                  200    ; number of keystrokes between auto-saves (default: 300)
      )

(add-hook 'minibuffer-setup-hook #'cursor-intangible-mode)

(setq use-short-answers t)
(global-auto-revert-mode t)

;; Delete trailing whitespace before save, except where it carries meaning
;; (patch files, Markdown hard line breaks).
(defun my-delete-trailing-whitespace ()
  "Delete trailing whitespace unless the current mode needs it."
  (unless (derived-mode-p 'diff-mode 'markdown-mode)
    (delete-trailing-whitespace)))

(add-hook 'before-save-hook #'my-delete-trailing-whitespace)

(provide 'base)
;;; base ends here
