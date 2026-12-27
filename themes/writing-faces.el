;;; writing-faces.el --- Shared faces for Writing -*- lexical-binding: t; -*-

;;; Commentary:
;; Both variants use the color roles from Neovim's lua/config/theme.lua.

;;; Code:

(require 'cl-lib)

(cl-defun writing-set-faces (theme &key bg fg dim muted line selection match
                                  red blue purple green add change delete text)
  "Apply the Neovim Writing palette to THEME.
BG and FG set the paper and ink.  DIM and MUTED separate borders and labels.
LINE, SELECTION and MATCH highlight text.  RED, BLUE, PURPLE and GREEN mark
diagnostics.  ADD, CHANGE, DELETE and TEXT shade diffs."
  (let (specs)
    (cl-flet ((paint (faces &rest attrs)
                (dolist (face faces)
                  (push (list face (list (list t attrs))) specs))))
      (paint '(default fringe solaire-default-face treemacs-window-background-face)
             :foreground fg :background bg)
      (paint '(cursor) :background fg)
      (paint '(vertical-border window-divider window-divider-first-pixel
               window-divider-last-pixel) :foreground dim :background bg)
      (paint '(line-number shadow whitespace-space whitespace-tab
               doom-dashboard-menu-desc doom-dashboard-loaded doom-dashboard-footer
               doom-dashboard-footer-icon) :foreground muted)
      (paint '(line-number-current-line tab-line-tab-current)
             :foreground fg :background line :weight 'bold)
      (paint '(hl-line solaire-hl-line-face) :background line)
      (paint '(company-tooltip company-tooltip-common)
             :foreground fg :background line)
      (paint '(mode-line mode-line-active mode-line-inactive header-line tab-line
               doom-modeline-panel) :foreground muted :background line :box nil)
      (paint '(doom-modeline-bar) :background dim)
      (paint '(doom-modeline-bar-inactive) :background line)
      (paint '(doom-modeline-evil-normal-state doom-modeline-evil-insert-state
               doom-modeline-evil-motion-state doom-modeline-evil-visual-state
               doom-modeline-evil-replace-state doom-modeline-evil-operator-state
               mode-line-buffer-id mode-line-emphasis) :foreground fg :weight 'bold)
      (paint '(region secondary-selection lazy-highlight evil-ex-lazy-highlight
               highlight vertico-current
               company-tooltip-selection mode-line-highlight)
             :foreground fg :background selection :extend t)
      (paint '(isearch show-paren-match query-replace evil-ex-search) :foreground fg :background match)
      (paint '(minibuffer-prompt completions-common-part orderless-match-face-0
               orderless-match-face-1 orderless-match-face-2 orderless-match-face-3
               doom-dashboard-banner treemacs-root-face org-document-title
               org-level-1 org-level-2 org-level-3 org-level-4 org-level-5
               org-level-6 org-level-7 org-level-8 markdown-header-face)
             :foreground fg :weight 'bold)
      (paint '(org-hide solaire-org-hide-face) :foreground bg)
      (paint '(link link-visited org-link markdown-link-face)
             :foreground fg :underline t)
      ;; Keep prose and code in the same ink, including fontified buffers.
      (paint '(doom-dashboard-menu-title dired-directory treemacs-directory-face
               treemacs-file-face org-code org-verbatim org-block org-table
               org-document-info org-meta-line markdown-code-face markdown-url-face
               font-lock-builtin-face font-lock-comment-face font-lock-constant-face
               font-lock-doc-face font-lock-function-name-face font-lock-keyword-face
               font-lock-negation-char-face font-lock-preprocessor-face
               font-lock-regexp-grouping-backslash font-lock-regexp-grouping-construct
               font-lock-string-face font-lock-type-face font-lock-variable-name-face
               font-lock-comment-delimiter-face font-lock-doc-markup-face
               font-lock-function-call-face font-lock-variable-use-face
               font-lock-property-name-face font-lock-property-use-face
               font-lock-regexp-face font-lock-escape-face font-lock-number-face
               font-lock-punctuation-face font-lock-operator-face
               font-lock-warning-face) :foreground fg)

      ;; Reserve color for diagnostics and changes.
      (paint '(error show-paren-mismatch diff-hl-delete git-gutter:deleted) :foreground red)
      (paint '(warning) :foreground purple)
      (paint '(success diff-hl-insert git-gutter:added) :foreground green)
      (paint '(diff-hl-change git-gutter:modified) :foreground blue)
      (paint '(flyspell-incorrect flycheck-error) :underline (list :style 'wave :color red))
      (paint '(flyspell-duplicate flycheck-warning) :underline (list :style 'wave :color purple))
      (paint '(flycheck-info) :underline (list :style 'wave :color blue))
      (paint '(diff-added magit-diff-added magit-diff-added-highlight)
             :foreground fg :background add :extend t)
      (paint '(diff-changed) :foreground fg :background change :extend t)
      (paint '(diff-removed magit-diff-removed magit-diff-removed-highlight)
             :foreground red :background delete :extend t)
      (paint '(diff-refine-changed) :foreground fg :background text)
      (paint '(magit-diff-context) :foreground muted :background bg)
      (paint '(magit-diff-context-highlight) :foreground fg :background line))
    (apply #'custom-theme-set-faces theme specs)))

(provide 'writing-faces)
;;; writing-faces.el ends here
