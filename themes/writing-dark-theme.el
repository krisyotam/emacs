;;; writing-dark-theme.el --- Writing Dark -*- lexical-binding: t; -*-

;;; Commentary:
;; The dark palette for the shared Writing faces.

;;; Code:

(require-theme 'writing-faces)

(deftheme writing-dark "Writing Dark from the Neovim writing profile."
  :kind 'color-scheme :family 'writing :background-mode 'dark)

(writing-set-faces 'writing-dark
  :bg "#1a1a1a" :fg "#c8c8c8" :dim "#585858" :muted "#999999"
  :line "#222222" :selection "#333333" :match "#444444"
  :red "#cc6666" :blue "#6699cc" :purple "#b294bb" :green "#8abeb7"
  :add "#1d2e1d" :change "#2e2e1d" :delete "#2e1d1d" :text "#3e3e1d")

(provide-theme 'writing-dark)
;;; writing-dark-theme.el ends here
