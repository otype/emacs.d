;;; -*- lexical-binding: t; -*-
;; Go is only read here, not written: highlighting, no LSP, linting or format on save.
;; https://github.com/dominikh/go-mode.el
(use-package go-mode
  :config
  ;; gofmt emits literal tabs and assumes eight-column tab stops.
  (add-hook 'go-mode-hook (lambda () (setq-local tab-width 8))))

(provide 'lang-go-read)
