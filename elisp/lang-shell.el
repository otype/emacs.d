;;; -*- lexical-binding: t; -*-
;; Shell scripts stay in the built-in `sh-mode', which knows zsh as well as bash
;; (`bash-ts-mode' does not). Flycheck runs shellcheck on sh and bash scripts;
;; shellcheck does not support zsh. Nothing is reformatted on save.
(add-hook 'sh-mode-hook #'flycheck-mode)
(add-hook 'sh-mode-hook #'smartparens-mode)

(provide 'lang-shell)
