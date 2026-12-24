;;; -*- lexical-binding: t; -*-
;; lsp-pyright provides fast Python type checking and completion via Pyright.
;; https://github.com/emacs-lsp/lsp-pyright
(defun my-python-lsp ()
  "Load lsp-pyright on first use and start LSP for this buffer."
  (require 'lsp-pyright)
  (lsp-deferred))

(use-package lsp-pyright
  :defer t
  :hook ((python-mode python-ts-mode) . my-python-lsp))

;; Format Python on save with apheleia and ruff (needs `ruff' installed).
(with-eval-after-load 'apheleia
  (dolist (mode '(python-mode python-ts-mode))
    (setf (alist-get mode apheleia-mode-alist) '(ruff-isort ruff))))
(add-hook 'python-mode-hook #'apheleia-mode)
(add-hook 'python-ts-mode-hook #'apheleia-mode)

(use-package pip-requirements
  :defer t)

;; `python-ts-mode' reads the same variable.
(setq-default python-indent-offset 4)

(provide 'lang-python)
