;;; -*- lexical-binding: t; -*-
;; HTML and templates, mostly for reading.
;; https://web-mode.org/
(use-package web-mode
  :mode (("\\.html?\\'" . web-mode)
         ("\\.erb\\'"   . web-mode)
         ("\\.ejs\\'"   . web-mode))
  :init
  (setq web-mode-markup-indent-offset  2
        web-mode-css-indent-offset     2
        web-mode-code-indent-offset    2
        web-mode-style-padding         2
        web-mode-script-padding        2))

(provide 'lang-web)
