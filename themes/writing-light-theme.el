;;; writing-light-theme.el --- Writing Light -*- lexical-binding: t; -*-

;;; Commentary:
;; The light palette for the shared Writing faces.

;;; Code:

(require-theme 'writing-faces)

(deftheme writing-light "Writing Light from the Neovim writing profile."
  :kind 'color-scheme :family 'writing :background-mode 'light)

(writing-set-faces 'writing-light
  :bg "#fafafa" :fg "#333333" :dim "#bcbcbc" :muted "#707070"
  :line "#f1f1f1" :selection "#e0e0e0" :match "#cccccc"
  :red "#ac4141" :blue "#5a6a8c" :purple "#7a5a8c" :green "#476f47"
  :add "#e1efe1" :change "#f2efd9" :delete "#f6e1e1" :text "#e6dfac")

(provide-theme 'writing-light)
;;; writing-light-theme.el ends here
