;;; -*- lexical-binding: t; -*-
;; Java through lsp-mode and Eclipse JDT LS. lsp-java downloads the server on the
;; first Java file; it needs a JDK 21 or newer on the PATH (mise: temurin-21).
;; https://github.com/emacs-lsp/lsp-java
(defun my-java-setup ()
  "Configure the current Java buffer and start LSP."
  (require 'lsp-java)
  (setq-local tab-width 4
              c-basic-offset 4)
  (smartparens-strict-mode 1)
  (lsp-deferred))

(use-package lsp-java
  :defer t
  :hook ((java-mode java-ts-mode) . my-java-setup))

(provide 'lang-java-lsp)
