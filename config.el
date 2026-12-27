;;; config.el -*- lexical-binding: t; -*-

;; ============================================================================
;; Evil - Esc exits insert mode (like real vim)
;; ============================================================================
(define-key evil-insert-state-map (kbd "<escape>") 'evil-normal-state)

;; ============================================================================
;; Server - Allow emacsclient to connect to this GUI frame
;; ============================================================================
(unless (daemonp)
  (require 'server)
  (unless (server-running-p)
    (server-start)))

;; ============================================================================
;; User Info
;; ============================================================================
(setq user-full-name "Kris Yotam"
      user-mail-address "kris@krisyotam.com")

;; ============================================================================
;; Theme & Appearance - Writing follows the desktop's Dark Style switch
;; ============================================================================
;; Plan9 uses nil for one background; Emacs 31 requires `unspecified'.
(defun kris/plan9-face-compat (args)
  "Correct Plan9's obsolete Magit face before Emacs installs it."
  (when (eq (car args) 'plan9)
    (setq args (copy-tree args))
    (dolist (spec (cadr (assq 'magit-diff-context (cdr args))))
      (let ((attrs (cadr spec)))
        (when (and (plist-member attrs :background)
                   (null (plist-get attrs :background)))
          (setf (plist-get attrs :background) 'unspecified)))))
  args)
(advice-add 'custom-theme-set-faces :filter-args #'kris/plan9-face-compat)

;; Disable syntax highlighting
(global-font-lock-mode -1)

(defvar kris/dark-mode nil "Track current theme state.")
(defvar kris/desktop-theme nil "Last Writing theme requested by the desktop.")

(defun kris/x-frame ()
  "Return a graphical X11 frame, including one on a hidden tag."
  (seq-find (lambda (frame) (eq (framep frame) 'x)) (frame-list)))

(defun kris/writing-theme ()
  "Read the control center's root property, defaulting to light."
  (let ((frame (kris/x-frame)))
    (if (and frame (equal (x-window-property "_SRS_APPEARANCE" frame nil 0) "dark"))
        'writing-dark
      'writing-light)))

(setq doom-theme (kris/writing-theme)
      kris/dark-mode (eq doom-theme 'writing-dark))

(defun kris/apply-theme (theme)
  "Switch to THEME without stacking color schemes."
  (unless (equal custom-enabled-themes (list theme))
    (load-theme theme t)
    (dolist (old (copy-sequence custom-enabled-themes))
      (unless (eq old theme) (disable-theme old))))
  (setq kris/dark-mode (or (eq theme 'writing-dark) (eq theme 'nibelung-dark))))

(defun kris/sync-appearance (&rest _)
  "Follow desktop changes, keeping manual overrides until the next change."
  (let ((theme (kris/writing-theme)))
    (unless (eq theme kris/desktop-theme)
      (kris/apply-theme theme)
      (setq kris/desktop-theme theme))))

(defun kris/watch-appearance (&rest _)
  "Subscribe once per Emacs session, then read the current appearance."
  (when-let* ((frame (kris/x-frame))
              (xprop (executable-find "xprop"))
              ((not (get-process "kris-appearance"))))
    ;; The format declaration interns the atom even on a fresh X display.
    ;; Use output only as a notification so split or batched lines are safe.
    (make-process :name "kris-appearance" :noquery t :connection-type 'pipe
                  :command (list xprop "-display" (frame-parameter frame 'display)
                                 "-root" "-spy" "-f" "_SRS_APPEARANCE" "8s"
                                 "_SRS_APPEARANCE")
                  :filter #'kris/sync-appearance)
    (kris/sync-appearance)))

(add-hook 'after-init-hook #'kris/watch-appearance)
(add-hook 'after-make-frame-functions #'kris/watch-appearance)

(defun kris/toggle-dark-mode ()
  "Toggle the Writing pair, or Plan9 and Nibelung, without stacking themes."
  (interactive)
  (let ((theme (pcase (car custom-enabled-themes)
                 ('writing-light 'writing-dark)
                 ('writing-dark 'writing-light)
                 ('nibelung-dark 'plan9)
                 (_ 'nibelung-dark))))
    (kris/apply-theme theme)
    (message "%s mode (%s)" (if kris/dark-mode "Dark" "Light") theme)))

;; Keybind: SPC t d (toggle dark mode)
(map! :leader
      :desc "Toggle dark mode" "t d" #'kris/toggle-dark-mode)

;; Force fully opaque frame (no transparency)
(set-frame-parameter nil 'alpha-background 100)
(add-to-list 'default-frame-alist '(alpha-background . 100))
(set-frame-parameter nil 'alpha '(100 . 100))
(add-to-list 'default-frame-alist '(alpha . (100 . 100)))

;; Font configuration
(setq doom-font (font-spec :family "JetBrainsMono Nerd Font" :size 14)
      doom-variable-pitch-font (font-spec :family "JetBrainsMono Nerd Font" :size 14)
      doom-big-font (font-spec :family "JetBrainsMono Nerd Font" :size 20))

;; Line numbers (absolute, not relative)
(setq display-line-numbers-type t)

;; Larger fringe for aesthetics
(setq-default left-fringe-width 16
              right-fringe-width 16)

;; ============================================================================
;; Custom Dashboard Banner
;; ============================================================================
(defun kris/dashboard-ascii-banner ()
  "Custom ASCII banner for doom dashboard."
  (let* ((banner '(
"                                                                              "
"  ██╗  ██╗██████╗ ██╗███████╗    ██╗   ██╗ ██████╗ ████████╗ █████╗ ███╗   ███╗"
"  ██║ ██╔╝██╔══██╗██║██╔════╝    ╚██╗ ██╔╝██╔═══██╗╚══██╔══╝██╔══██╗████╗ ████║"
"  █████╔╝ ██████╔╝██║███████╗     ╚████╔╝ ██║   ██║   ██║   ███████║██╔████╔██║"
"  ██╔═██╗ ██╔══██╗██║╚════██║      ╚██╔╝  ██║   ██║   ██║   ██╔══██║██║╚██╔╝██║"
"  ██║  ██╗██║  ██║██║███████║       ██║   ╚██████╔╝   ██║   ██║  ██║██║ ╚═╝ ██║"
"  ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝╚══════╝       ╚═╝    ╚═════╝    ╚═╝   ╚═╝  ╚═╝╚═╝     ╚═╝"
"                                                                              "))
         (longest-line (apply #'max (mapcar #'length banner))))
    (put-text-property
     (point)
     (dolist (line banner (point))
       (insert (+doom-dashboard--center
                +doom-dashboard--width
                (concat line (make-string (max 0 (- longest-line (length banner))) 32)))
               "\n"))
     'face 'doom-dashboard-banner)))

(setq +doom-dashboard-ascii-banner-fn #'kris/dashboard-ascii-banner)

;; Plan9 theme colors for dashboard
(custom-theme-set-faces! '(plan9 nibelung-dark)
  '(doom-dashboard-menu-title :foreground "#B8996F")  ; Muted yellow
  '(doom-dashboard-menu-desc :foreground "#4A6FA5"))  ; Blue - keybindings like SPC f r

;; Custom dashboard menu items
(setq +doom-dashboard-menu-sections
      '(("Open notes"
         :icon (nerd-icons-faicon "nf-fa-book" :face 'doom-dashboard-menu-title)
         :when (featurep! :lang org +roam)
         :action org-roam-node-find)
        ("Open project"
         :icon (nerd-icons-octicon "nf-oct-repo" :face 'doom-dashboard-menu-title)
         :action projectile-switch-project)
        ("Recently opened files"
         :icon (nerd-icons-faicon "nf-fa-file_text" :face 'doom-dashboard-menu-title)
         :action recentf-open-files)
        ("Open paper feeds"
         :icon (nerd-icons-faicon "nf-fa-rss" :face 'doom-dashboard-menu-title)
         :when (featurep! :app rss)
         :action kris/elfeed-open)
        ("Open private configuration"
         :icon (nerd-icons-octicon "nf-oct-gear" :face 'doom-dashboard-menu-title)
         :when (file-directory-p doom-user-dir)
         :action doom/open-private-config)
        ("Open documentation"
         :icon (nerd-icons-faicon "nf-fa-book" :face 'doom-dashboard-menu-title)
         :action doom/help)))

;; ============================================================================
;; Org Mode Base Configuration
;; ============================================================================
;; Use the same vault as notes.krisyotam.com (cmd/notes/env.go).
;; NOTES_DIR overrides its default; resolve symlinks before Org-roam indexes it.
(defvar kris/notes-directory
  (file-name-as-directory
   (file-truename
    (let ((notes-dir (getenv "NOTES_DIR")))
      (if (and notes-dir (not (string-empty-p notes-dir)))
          (expand-file-name notes-dir)
        (expand-file-name "~/text/slipbox/")))))
  "Permanent slipbox shared with notes.krisyotam.com.")

(setq org-directory kris/notes-directory
      org-roam-directory kris/notes-directory)

;; Pretty org-mode settings
(after! org
  (setq org-hide-emphasis-markers t
        org-link-descriptive t
        org-pretty-entities t
        org-startup-indented t
        org-startup-folded 'showall      ; Show everything expanded
        org-startup-with-inline-images t
        org-image-actual-width '(400)
        org-cycle-open-archived-trees t  ; Don't hide archived
        org-catch-invisible-edits 'show-and-error
        org-hide-drawer-startup nil      ; Never hide drawers on startup
        org-cycle-hide-drawers nil)      ; Never collapse drawers with TAB

  ;; Force drawers to stay open
  (remove-hook 'org-cycle-hook #'org-cycle-hide-drawers))

;; org-superstar for beautiful bullets
(after! org-superstar
  (setq org-superstar-headline-bullets-list '("◉" "○" "◈" "◇" "▣")
        org-superstar-item-bullet-alist '((?- . ?•) (?+ . ?➤))))


;; ============================================================================
;; Org-Roam Configuration (Obsidian-like functionality)
;; ============================================================================
(after! org-roam
  ;; The site reads Markdown directly in the vault root.  Use absolute targets
  ;; so invoking a command from a project, nested note, or side pane is safe.
  (setq org-roam-directory kris/notes-directory
        org-roam-dailies-directory "./"
        org-roam-db-gc-threshold most-positive-fixnum
        org-roam-completion-everywhere t
        org-roam-capture-templates
        (mapcar (lambda (entry)
                  (list (car entry) (cdr entry) 'plain "%?"
                        :target (list 'file+head
                                      (expand-file-name "${slug}.md" kris/notes-directory)
                                      "")
                        :unnarrowed t))
                '(("d" . "note") ("z" . "zettel") ("t" . "topic")))
        org-roam-dailies-capture-templates
        `(("d" "daily note" plain "- %?"
           :target (file+head ,(expand-file-name "%<%Y-%m-%d>.md" kris/notes-directory) "")
           :unnarrowed t))))

;; ============================================================================
;; Org-Roam-UI (Graph Visualization)
;; ============================================================================
(use-package! org-roam-ui
  :after org-roam
  :config
  (setq org-roam-ui-sync-theme t
        org-roam-ui-follow t
        org-roam-ui-update-on-save t
        org-roam-ui-open-on-start nil))

;; ============================================================================
;; MD-Roam (Support for existing Markdown files)
;; ============================================================================
(use-package! md-roam
  :after org-roam
  :config
  (setq md-roam-file-extension "md")
  ;; Include .md files in org-roam
  (setq org-roam-file-extensions '("org" "md"))
  (load! "lisp/slipbox")
  (md-roam-mode 1)
  (advice-remove 'markdown-follow-wiki-link #'md-roam-follow-wiki-link)
  (advice-add 'markdown-follow-wiki-link :around #'kris/slipbox-follow-wiki-link))

(after! org
  ;; Doom's project note captures otherwise write notes.org into each project.
  (setq org-default-notes-file (expand-file-name "inbox.md" kris/notes-directory))
  (dolist (key '("n" "pn" "on"))
    (setf (alist-get key org-capture-templates nil nil #'equal)
          '("Slipbox note" plain (function kris/slipbox-org-capture-target)
            "%?\n" :unnarrowed t)))
  (setf (alist-get "j" org-capture-templates nil nil #'equal)
        `("Daily note" plain
          (file kris/slipbox-daily-file)
          "- %?\n" :unnarrowed t)))

;; ============================================================================
;; LaTeX & Math Rendering
;; ============================================================================
(after! org
  ;; Use dvisvgm for crisp SVG previews
  (setq org-preview-latex-default-process 'dvisvgm)

  ;; Styling: scale to match prose, pure black, NO background
  (plist-put org-format-latex-options :scale 0.85)
  (plist-put org-format-latex-options :foreground 'default)
  (plist-put org-format-latex-options :background 'default)

  ;; Extended LaTeX packages for complex equations
  (setq org-latex-packages-alist
        '(("" "amsmath" t)        ; Advanced math environments
          ("" "amssymb" t)        ; Math symbols
          ("" "amsthm" t)         ; Theorem environments
          ("" "mathtools" t)      ; Extensions to amsmath
          ("" "physics" t)        ; Physics notation (bra-ket, derivatives)
          ("" "siunitx" t)        ; SI units
          ("" "mhchem" t)         ; Chemical formulas
          ("" "cancel" t)         ; Strike-through in equations
          ("" "mathrsfs" t)       ; Script fonts (\mathscr)
          ("" "bm" t)             ; Bold math
          ("" "esint" t)          ; More integral signs
          ("" "tikz" t)           ; Diagrams
          ("" "pgfplots" t)))     ; Plots

  ;; Custom LaTeX preamble for extra commands (pure black math - no blue)
  ;; Replace our previous preamble when reloading instead of appending it.
  (dolist (marker '("\n\\newcommand{\\R}" "\n\\providecommand{\\R}"))
    (when-let ((start (string-match (regexp-quote marker) org-format-latex-header)))
      (setq org-format-latex-header (substring org-format-latex-header 0 start))))
  (setq org-format-latex-header
        (concat org-format-latex-header
                "\n\\providecommand{\\R}{\\mathbb{R}}"
                "\n\\providecommand{\\N}{\\mathbb{N}}"
                "\n\\providecommand{\\Z}{\\mathbb{Z}}"
                "\n\\providecommand{\\Q}{\\mathbb{Q}}"
                "\n\\providecommand{\\C}{\\mathbb{C}}"
                "\n\\providecommand{\\norm}[1]{\\left\\lVert#1\\right\\rVert}"
                "\n\\providecommand{\\abs}[1]{\\left|#1\\right|}"
                "\n\\providecommand{\\Tr}{\\operatorname{Tr}}"
                "\n\\providecommand{\\rank}{\\operatorname{rank}}"
                "\n\\providecommand{\\sgn}{\\operatorname{sgn}}")))

;; Auto-toggle LaTeX fragments
(use-package! org-fragtog
  :after org
  :hook (org-mode . org-fragtog-mode))

;; ============================================================================
;; Split Pane Preview (Raw Left, Rendered Right)
;; ============================================================================
(defun kris/note-html-file ()
  "Render the current Org or Markdown buffer to a temporary local HTML file."
  (unless (derived-mode-p 'org-mode 'markdown-mode)
    (user-error "Open an Org or Markdown note first"))
  (let ((output-file (make-temp-file "note-preview-" nil ".html"))
        (source (current-buffer)))
    (condition-case err
        (progn
          (if (derived-mode-p 'org-mode)
              (progn
                (require 'ox-html)
                (org-export-to-file 'html output-file nil nil nil nil nil))
            (unless (executable-find "pandoc")
              (user-error "Markdown preview requires pandoc"))
            (with-temp-buffer
              (let* ((output (current-buffer))
                     (status (with-current-buffer source
                               (call-process-region (point-min) (point-max) "pandoc"
                                                    nil (list output t) nil
                                                    "-f" "markdown" "-t" "html5"
                                                    "--mathjax" "--standalone"))))
                (unless (eq status 0)
                  (user-error "Markdown preview failed: %s" (string-trim (buffer-string))))
                (write-region (point-min) (point-max) output-file nil 'silent))))
          output-file)
      (error (delete-file output-file) (signal (car err) (cdr err))))))

(defun kris/org-split-preview ()
  "Preview the current note in a local HTML pane to the right."
  (interactive)
  (let ((html-file (kris/note-html-file)))
    (split-window-right)
    (other-window 1)
    (eww-open-file html-file)))

(defun kris/org-preview-in-browser ()
  "Preview the current Org or Markdown note in the browser."
  (interactive)
  (browse-url-of-file (kris/note-html-file)))

(defun kris/note-render-math ()
  "Render math throughout the current Org or Markdown note."
  (interactive)
  (cond ((derived-mode-p 'org-mode) (org-latex-preview '(16)))
        ((derived-mode-p 'markdown-mode) (texfrag-document))
        (t (user-error "Open an Org or Markdown note first"))))

(defun kris/note-clear-math ()
  "Clear math previews throughout the current note."
  (interactive)
  (cond ((derived-mode-p 'org-mode) (org-clear-latex-preview (point-min) (point-max)))
        ((derived-mode-p 'markdown-mode) (texfrag-clearout-region (point-min) (point-max)))
        (t (user-error "Open an Org or Markdown note first"))))

;; ============================================================================
;; Writing Environment
;; ============================================================================
;; Olivetti for centered writing - only when single window
(use-package! olivetti
  :config
  (setq olivetti-body-width 100)

  (defun kris/olivetti-single-window ()
    "Enable olivetti only when there's a single window."
    (if (= (count-windows) 1)
        (olivetti-mode 1)
      (olivetti-mode -1)))

  (defun kris/update-olivetti-all-windows ()
    "Update olivetti state in all windows."
    (dolist (win (window-list))
      (with-current-buffer (window-buffer win)
        (when (derived-mode-p 'org-mode 'markdown-mode 'LaTeX-mode 'text-mode)
          (kris/olivetti-single-window)))))

  (add-hook 'window-configuration-change-hook #'kris/update-olivetti-all-windows)
  (add-hook 'org-mode-hook #'kris/olivetti-single-window)
  (add-hook 'markdown-mode-hook #'kris/olivetti-single-window)
  (add-hook 'LaTeX-mode-hook #'kris/olivetti-single-window)
  (add-hook 'text-mode-hook #'kris/olivetti-single-window))

;; Mixed pitch mode for prose
(use-package! mixed-pitch
  :hook (org-mode . mixed-pitch-mode))

;; Markdown rendering with LaTeX math support
(after! markdown-mode
  (setq markdown-enable-math t
        markdown-fontify-code-blocks-natively t
        markdown-command "pandoc -f markdown -t html5 --mathjax --standalone"))

;; texfrag — inline LaTeX preview in markdown buffers (like org-fragtog for org)
;; Renders \(...\) inline and \[...\] display math as SVG overlays
(use-package! texfrag
  :after markdown-mode
  :config
  (setq texfrag-preview-buffer-at-start t)
  (defun kris/texfrag-cache-directory ()
    "Keep generated math files out of note and project directories."
    (setq-local texfrag-subdir
                (expand-file-name
                 (secure-hash 'sha256
                              (or (buffer-file-name (buffer-base-buffer)) (buffer-name)))
                 (expand-file-name "texfrag/" doom-cache-dir))))
  (add-hook 'texfrag-mode-hook #'kris/texfrag-cache-directory)
  ;; Restore the package's parser: it supports $, $$, \(...\), \[...\],
  ;; and environments.  The old custom replacements had invalid escaping.
  (setq texfrag-LaTeX-frag-alist
        (eval (car (get 'texfrag-LaTeX-frag-alist 'standard-value)) t))
  ;; Inherit LaTeX packages from org config
  (setq texfrag-header-default
        (concat "\\documentclass{article}\n"
                "\\usepackage{amsmath}\n"
                "\\usepackage{amssymb}\n"
                "\\usepackage{amsthm}\n"
                "\\usepackage{mathtools}\n"
                "\\usepackage{physics}\n"
                "\\usepackage{mathrsfs}\n"
                "\\usepackage{bm}\n"
                "\\usepackage{cancel}\n"
                "\\providecommand{\\R}{\\mathbb{R}}\n"
                "\\providecommand{\\N}{\\mathbb{N}}\n"
                "\\providecommand{\\Z}{\\mathbb{Z}}\n"
                "\\providecommand{\\Q}{\\mathbb{Q}}\n"
                "\\providecommand{\\C}{\\mathbb{C}}\n"
                "\\providecommand{\\norm}[1]{\\left\\lVert#1\\right\\rVert}\n"
                "\\providecommand{\\abs}[1]{\\left|#1\\right|}\n"
                "\\providecommand{\\Tr}{\\operatorname{Tr}}\n"
                "\\providecommand{\\rank}{\\operatorname{rank}}\n"
                "\\providecommand{\\sgn}{\\operatorname{sgn}}\n"
                "\\pagestyle{empty}\n"))
  :hook (markdown-mode . texfrag-mode))

;; Markdown preview inside Emacs using eww
(defun kris/markdown-preview ()
  "Preview the current Markdown buffer as local HTML in eww."
  (interactive)
  (unless (derived-mode-p 'markdown-mode)
    (user-error "Not in markdown-mode"))
  (eww-open-file (kris/note-html-file)))

;; Bind to SPC m P (capital P to avoid conflicts)
(map! :after markdown-mode
      :map markdown-mode-map
      :localleader
      "P" #'kris/markdown-preview)

;; LaTeX / AUCTeX configuration
(after! tex
  (setq TeX-auto-save t
        TeX-parse-self t
        TeX-save-query nil
        TeX-PDF-mode t
        TeX-view-program-selection '((output-pdf "PDF Tools"))
        TeX-source-correlate-mode t
        TeX-source-correlate-start-server t)
  (add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer))

;; LaTeX keybindings - use b for build, V for view
(map! :after latex
      :map LaTeX-mode-map
      :localleader
      "b" #'TeX-command-run-all      ; build/compile
      "V" #'TeX-view                  ; View PDF (capital V)
      "L" #'TeX-recenter-output-buffer)

;; Also add global keybindings for LaTeX
(map! :after latex
      :map LaTeX-mode-map
      "C-c b" #'TeX-command-run-all
      "C-c v" #'TeX-view)

;; ============================================================================
;; Keybindings
;; ============================================================================
(map! :leader
      (:prefix ("n" . "notes")
       :desc "Find node" "f" #'org-roam-node-find
       :desc "Insert link" "i" #'org-roam-node-insert
       :desc "Capture" "c" #'org-roam-capture
       :desc "Buffer toggle" "b" #'org-roam-buffer-toggle
       :desc "Dailies today" "t" #'org-roam-dailies-goto-today
       :desc "Dailies date" "d" #'org-roam-dailies-goto-date
       :desc "Graph UI" "g" #'org-roam-ui-open
       :desc "Sync database" "s" #'org-roam-db-sync)

      (:prefix ("m" . "math/preview")
       :desc "Live preview (split)" "p" #'kris/org-split-preview
       :desc "Preview in browser" "b" #'kris/org-preview-in-browser
       :desc "Render all LaTeX" "l" #'kris/note-render-math
       :desc "Clear LaTeX renders" "c" #'kris/note-clear-math)

      (:prefix ("p" . "panes")
       :desc "Open pane (split right)" "o" #'split-window-right
       :desc "Close pane" "c" #'delete-window
       :desc "Balance panes" "b" #'balance-windows
       :desc "Grow pane" "g" #'enlarge-window-horizontally
       :desc "Shrink pane" "s" #'shrink-window-horizontally
       :desc "Pane left" "h" #'windmove-left
       :desc "Pane down" "j" #'windmove-down
       :desc "Pane up" "k" #'windmove-up
       :desc "Pane right" "l" #'windmove-right
       ;; Legacy pane functions
       :desc "Open note in new pane" "n" #'kris/open-note-in-new-pane
       :desc "Reset to single pane" "r" #'kris/reset-to-single-pane))

;; ============================================================================
;; Sliding Panes / Kris Yotam - Mode
;; ============================================================================
;; Open notes side-by-side like stacked tabs in Obsidian

(defvar kris/pane-width 80
  "Width of each sliding pane.")

(defun kris/open-in-new-pane (function)
  "Run FUNCTION in a new pane, restoring the layout if it fails or is quit."
  (let* ((origin (selected-window))
         (pane (split-window-right
                (when (>= (window-total-width) (+ kris/pane-width window-min-width))
                  kris/pane-width))))
    (select-window pane)
    (condition-case err
        (funcall function)
      ((error quit)
       (when (window-live-p pane) (delete-window pane))
       (when (window-live-p origin) (select-window origin))
       (signal (car err) (cdr err))))))

(defun kris/open-note-in-new-pane ()
  "Find or create a slipbox note in a pane, including on narrow frames."
  (interactive)
  (kris/open-in-new-pane #'org-roam-node-find))

(defun kris/open-link-in-new-pane ()
  "Open the Markdown or Org link at point in a new pane."
  (interactive)
  (cond ((derived-mode-p 'markdown-mode)
         (unless (or (markdown-link-p) (markdown-wiki-link-p)
                     (nth 3 (markdown-link-at-pos (point))))
           (user-error "No note link at point"))
         (kris/open-in-new-pane (lambda () (markdown-follow-thing-at-point nil))))
        ((derived-mode-p 'org-mode)
         (unless (eq (org-element-type (org-element-context)) 'link)
           (user-error "No note link at point"))
         (kris/open-in-new-pane
          (lambda ()
            (let ((org-link-frame-setup (cons '(file . find-file) org-link-frame-setup)))
              (org-open-at-point)))))
        (t (user-error "No note link at point"))))

(defun kris/close-rightmost-pane ()
  "Close the rightmost pane."
  (interactive)
  (let ((win (window-at (- (frame-width) 2) (/ (frame-height) 2))))
    (when (and win (not (eq win (selected-window))))
      (delete-window win))))

(defun kris/scroll-panes-left ()
  "Scroll all panes left (close leftmost, keep focus)."
  (interactive)
  (delete-window (window-at 0 (/ (frame-height) 2))))

(defun kris/reset-to-single-pane ()
  "Close all other panes, keep current note."
  (interactive)
  (delete-other-windows))

;; Follow links into new panes by default
(setq org-link-frame-setup
      '((vm . vm-visit-folder-other-frame)
        (vm-istrm . vm-visit-imap-folder-other-frame)
        (gnus . org-gnus-no-new-news)
        (file . find-file-other-window)  ; Opens links in other window
        (wl . wl-other-frame)))

;; Horizontal scroll/swipe to switch panes (mouse/trackpad)
(global-set-key (kbd "<mouse-6>") (lambda () (interactive) (other-window -1)))
(global-set-key (kbd "<mouse-7>") (lambda () (interactive) (other-window 1)))
(global-set-key (kbd "<S-wheel-left>") (lambda () (interactive) (other-window -1)))
(global-set-key (kbd "<S-wheel-right>") (lambda () (interactive) (other-window 1)))
(global-set-key (kbd "<S-wheel-up>") (lambda () (interactive) (other-window -1)))
(global-set-key (kbd "<S-wheel-down>") (lambda () (interactive) (other-window 1)))


;; Only show scrollbar on focused window
(scroll-bar-mode -1)  ; Disable globally first

(defun kris/toggle-scrollbar-on-focus ()
  "Show scrollbar only on selected window."
  (walk-windows
   (lambda (win)
     (set-window-scroll-bars win nil nil nil nil))  ; Hide all
   nil t)
  (set-window-scroll-bars (selected-window) 12 'right nil nil))  ; Show on current

(add-hook 'window-selection-change-functions
          (lambda (_) (kris/toggle-scrollbar-on-focus)))
(add-hook 'window-configuration-change-hook #'kris/toggle-scrollbar-on-focus)


;; ============================================================================
;; Performance Optimizations
;; ============================================================================
(setq gc-cons-threshold (* 100 1024 1024)  ; 100MB
      read-process-output-max (* 1024 1024) ; 1MB
      company-idle-delay 0.2
      which-key-idle-delay 0.3)

;; ============================================================================
;; Treemacs (Sidebar file tree)
;; ============================================================================
(after! treemacs
  (setq treemacs-width 30
        treemacs-position 'left))

;; ============================================================================
;; Elfeed - Academic Research Feed Reader
;; ============================================================================
;; Keep the existing database when enabling Doom's RSS module.
(when (file-exists-p (expand-file-name "~/.elfeed/index"))
  (setq elfeed-db-directory (expand-file-name "~/.elfeed/")))

(after! elfeed
  (setq elfeed-feeds
        '(
          ;; ========================================
          ;; LLMs & AI (PRIMARY FOCUS)
          ;; Training methods, alignment, advances
          ;; ========================================
          ("https://rss.arxiv.org/rss/cs.LG" llm ml arxiv)      ; Machine Learning
          ("https://rss.arxiv.org/rss/cs.CL" llm nlp arxiv)     ; Computation & Language
          ("https://rss.arxiv.org/rss/cs.AI" llm ai arxiv)      ; Artificial Intelligence
          ("https://rss.arxiv.org/rss/cs.NE" llm neural arxiv)  ; Neural & Evolutionary
          ("https://rss.arxiv.org/rss/stat.ML" llm stats arxiv) ; Statistical ML

          ;; ========================================
          ;; Marine Biology
          ;; Cetaceans, orcas, migration, acoustics
          ;; ========================================
          ;; bioRxiv feeds
          ("https://connect.biorxiv.org/biorxiv_xml.php?subject=zoology" marine bio biorxiv)
          ("https://connect.biorxiv.org/biorxiv_xml.php?subject=animal_behavior_and_cognition" marine bio biorxiv)
          ("https://connect.biorxiv.org/biorxiv_xml.php?subject=ecology" marine bio biorxiv)
          ;; PubMed custom searches (cetaceans, orcas, marine acoustics)
          ;; Add a real generated PubMed RSS URL here; 1234567 was a placeholder.
          ;; PLOS ONE Marine Mammals
          ("https://journals.plos.org/plosone/feed/atom?filterSubjects=Marine+mammals" marine plos)
          ;; Nature Marine Biology
          ("https://feeds.nature.com/subjects/marine-biology.rss" marine nature)

          ;; ========================================
          ;; Pedagogy & Education
          ;; STEAM and mathematics education
          ;; ========================================
          ("https://rss.arxiv.org/rss/physics.ed-ph" pedagogy physics-ed arxiv)  ; Physics Education
          ("https://rss.arxiv.org/rss/math.HO" pedagogy math-ed arxiv)           ; Math History/Overview
          ;; Education journals
          ("https://www.tandfonline.com/feed/rss/ujme20" pedagogy math-ed journal)  ; Journal of Math Ed
          ("https://link.springer.com/search.rss?facet-journal-id=40594&search-within=Journal&query=" pedagogy stem journal)))

  ;; Show saved unread papers even when the last update was months ago.
  (setq elfeed-search-filter "+unread")

  ;; ========================================
  ;; Quick filters for each research area
  ;; ========================================
  (defun kris/elfeed-llm ()
    "Show only LLM/AI papers."
    (interactive)
    (elfeed-search-set-filter "+unread +llm"))

  (defun kris/elfeed-marine ()
    "Show only marine biology papers."
    (interactive)
    (elfeed-search-set-filter "+unread +marine"))

  (defun kris/elfeed-pedagogy ()
    "Show only pedagogy/education papers."
    (interactive)
    (elfeed-search-set-filter "+unread +pedagogy"))

  (defun kris/elfeed-all ()
    "Show all unread papers."
    (interactive)
    (elfeed-search-set-filter "+unread"))

  ;; Keybindings for filters (in elfeed search mode)
  (map! :map elfeed-search-mode-map
        :n "L" #'kris/elfeed-llm
        :n "M" #'kris/elfeed-marine
        :n "P" #'kris/elfeed-pedagogy
        :n "A" #'kris/elfeed-all
        ;; Fetch/update feeds
        :n "g r" #'elfeed-search-fetch
        :n "g R" #'elfeed-search-update--force
        :n "R" #'elfeed-update)

  ;; Entry display settings
  (setq elfeed-show-entry-switch #'pop-to-buffer
        elfeed-show-entry-delete #'elfeed-kill-buffer)

  ;; Larger entry display for reading abstracts
  (add-hook 'elfeed-show-mode-hook
            (lambda ()
              (setq-local shr-max-width 80)
              (visual-line-mode 1))))

;; ============================================================================
;; Elfeed-Score - Numerical scoring for entries
;; ============================================================================
(use-package! elfeed-score
  :after elfeed
  :init
  (setq elfeed-score-serde-score-file
        (expand-file-name "elfeed-score.el" doom-user-dir))
  :config
  (elfeed-score-enable)

  ;; Sort by score in search view
  (setq elfeed-search-sort-function #'elfeed-score-sort)

  ;; Show score in search format
  (setq elfeed-search-print-entry-function #'elfeed-score-print-entry)

  ;; Keybindings for scoring
  (map! :map elfeed-search-mode-map
        :n "=" #'kris/elfeed-set-score
        :n "+" (cmd! (kris/elfeed-adjust-score 10))
        :n "-" (cmd! (kris/elfeed-adjust-score -10))))

(defun kris/elfeed-open ()
  "Open Elfeed and refresh its saved entries without fetching the network."
  (interactive)
  (require 'elfeed)
  (elfeed)
  (elfeed-search-update t))

(defun kris/elfeed-fetch-visible ()
  "Update the feeds visible in the reader, opening it when necessary."
  (interactive)
  (unless (derived-mode-p 'elfeed-search-mode) (kris/elfeed-open))
  (elfeed-search-fetch-visible))

(defun kris/elfeed-explain-score ()
  "Explain selected paper scores from the reader."
  (interactive)
  (unless (derived-mode-p 'elfeed-search-mode) (kris/elfeed-open))
  (unless (elfeed-search-selected t) (user-error "No paper selected"))
  (elfeed-score-explain))

(defun kris/elfeed-set-score (score)
  "Prompt for SCORE instead of silently resetting selected papers to zero."
  (interactive "nPaper score: ")
  (unless (elfeed-search-selected t) (user-error "No paper selected"))
  (elfeed-score-set-score score))

(defun kris/elfeed-adjust-score (delta)
  "Change each selected paper's own score by DELTA."
  (dolist (entry (or (elfeed-search-selected) (user-error "No paper selected")))
    (elfeed-score-scoring-set-score-on-entry
     entry (+ (elfeed-score-scoring-get-score-from-entry entry) delta) t)
    (elfeed-search-update-entry entry)))

;; Elfeed keybindings
(map! :leader
      (:prefix ("e" . "elfeed")
       :desc "Open Elfeed" "e" #'kris/elfeed-open
       :desc "Update feeds" "u" #'elfeed-update
       :desc "Update visible feeds" "f" #'kris/elfeed-fetch-visible
       :desc "Score explain" "s" #'kris/elfeed-explain-score))

;; ============================================================================
;; Research Workflow - Bibliography & Paper Management
;; Based on Ahmed Khaled's EmacsConf 2021 talk
;; ============================================================================

;; Library paths
(defconst kris/bib-libraries
  (list (expand-file-name "sci.bib" kris/notes-directory)
        (expand-file-name "~/sci/sci.bib")))
(defconst kris/main-bib-library (nth 0 kris/bib-libraries))
(defconst kris/pdf-library-paths (list (expand-file-name "~/sci/")))
(defconst kris/main-pdf-library (nth 0 kris/pdf-library-paths))
(defconst kris/bib-notes-dir kris/notes-directory)

;; ============================================================================
;; arXiv Import Functions (defined globally, not inside use-package)
;; Uses org-ref style completing-read for library selection
;; ============================================================================

;; Custom arXiv import with library prompt (like org-ref)
(defun kris/arxiv-to-library (arxiv-id)
  "Fetch arXiv paper by ARXIV-ID, prompt for library, download PDF, add BibTeX."
  (interactive
   (list (read-string "arXiv ID: "
                      (when (car kill-ring)
                        (let ((kill (car kill-ring)))
                          (when (string-match "\\([0-9]\\{4\\}\\.[0-9]\\{4,5\\}\\)" kill)
                            (match-string 1 kill)))))))
  (let* ((bibfile (completing-read "Bibfile: " kris/bib-libraries nil t nil nil kris/main-bib-library))
         (pdfdir kris/main-pdf-library))
    (kris/arxiv-fetch-and-add arxiv-id bibfile pdfdir)))

(defun kris/arxiv-normalize-id (input)
  "Validate INPUT as a modern or legacy arXiv ID or paper URL."
  (let* ((case-fold-search nil)
         (id (string-trim input))
         (id (replace-regexp-in-string "\\`https?://\\(?:export\\.\\)?arxiv\\.org/\\(?:abs\\|pdf\\)/" "" id))
         (id (replace-regexp-in-string "\\.pdf\\'" "" id)))
    (unless (string-match-p
             "\\`\\(?:[0-9]\\{4\\}\\.[0-9]\\{4,5\\}\\|[a-z-]+\\(?:\\.[A-Z][A-Z]\\)?/[0-9]\\{7\\}\\)\\(?:v[0-9]+\\)?\\'" id)
      (user-error "Invalid arXiv ID: %s" input))
    id))

;; Import arXiv paper from the current entry (press 'a').
(defun kris/elfeed-arxiv-to-library ()
  "Import the current Elfeed paper, prompting for a bibliography."
  (interactive)
  (let* ((entry (cond ((derived-mode-p 'elfeed-show-mode) elfeed-show-entry)
                      ((derived-mode-p 'elfeed-search-mode) (elfeed-search-selected t))))
         (link (and entry (elfeed-entry-link entry))))
    (unless (and link (string-match-p "\\`https?://\\(?:export\\.\\)?arxiv\\.org/\\(?:abs\\|pdf\\)/" link))
      (user-error "Select an arXiv paper first"))
    (kris/arxiv-to-library (kris/arxiv-normalize-id link))))

(defun kris/arxiv-fetch-callback (status arxiv-id pdf-url bibfile pdfdir)
  "Save an arXiv response, reporting STATUS errors and cleaning up its buffer."
  (unwind-protect
      (condition-case err
          (progn
            (when (plist-get status :error)
              (error "Request failed: %S" (plist-get status :error)))
            (unless (and (boundp 'url-http-response-status)
                         (equal url-http-response-status 200))
              (error "arXiv returned HTTP %s" (bound-and-true-p url-http-response-status)))
            (goto-char (point-min))
            (unless (re-search-forward "\r?\n\r?\n" nil t)
              (error "Missing HTTP response body"))
            (let* ((xml (libxml-parse-xml-region (point) (point-max)))
                   (entry (car (dom-by-tag xml 'entry)))
                   (title (string-join (split-string (dom-text (car (dom-by-tag entry 'title)))) " "))
                   (authors (mapcar (lambda (a) (string-trim (dom-text (car (dom-by-tag a 'name)))))
                                    (dom-by-tag entry 'author)))
                   (published (dom-text (car (dom-by-tag entry 'published))))
                   (key (concat "arxiv-" (replace-regexp-in-string "/" "-" arxiv-id)))
                   (pdf-file (expand-file-name (concat key ".pdf") pdfdir))
                   (visiting (find-buffer-visiting bibfile)))
              (unless (and entry (not (string-empty-p title)) authors
                           (string-match-p "\\`[0-9]\\{4\\}-" published)
                           (not (string-equal (downcase title) "error")))
                (error "No valid paper returned for %s" arxiv-id))
              (when (and visiting (buffer-modified-p visiting))
                (user-error "Save %s before importing" bibfile))
              (when (file-exists-p pdf-file)
                (user-error "Paper already exists: %s" pdf-file))
              (with-temp-buffer
                (when (file-exists-p bibfile) (insert-file-contents bibfile))
                (goto-char (point-min))
                (when (re-search-forward (concat "@[[:alpha:]]+{[[:space:]]*" (regexp-quote key) "[[:space:]]*,") nil t)
                  (user-error "Bibliography already contains %s" key)))
              (let ((temp (make-temp-file (expand-file-name ".arxiv-" pdfdir))))
                (unwind-protect
                    (progn
                      (url-copy-file pdf-url temp t)
                      (with-temp-buffer
                        (insert-file-contents-literally temp nil 0 5)
                        (unless (equal (buffer-string) "%PDF-")
                          (error "arXiv returned a non-PDF download")))
                      (rename-file temp pdf-file))
                  (when (file-exists-p temp) (delete-file temp))))
              (condition-case write-error
                  (with-temp-buffer
                    (insert (format "\n@article{%s,\n  author = {%s},\n  title = {%s},\n  year = {%s},\n  journal = {arXiv},\n  eprint = {%s},\n  archivePrefix = {arXiv},\n  url = {https://arxiv.org/abs/%s},\n  file = {%s},\n}\n"
                                    key (string-join authors " and ") title
                                    (substring published 0 4) arxiv-id arxiv-id pdf-file))
                    (append-to-file (point-min) (point-max) bibfile))
                (error
                 (delete-file pdf-file)
                 (signal (car write-error) (cdr write-error))))
              (when visiting (with-current-buffer visiting (revert-buffer t t)))
              (message "Added %s to %s" key (file-name-nondirectory bibfile))))
        (error (display-warning 'kris/research (format "arXiv import failed: %s" (error-message-string err)) :error)))
    (kill-buffer (current-buffer))))

(defun kris/arxiv-fetch-and-add (input bibfile pdfdir)
  "Fetch arXiv INPUT, save its PDF to PDFDIR, and append BibTeX to BIBFILE."
  (require 'url)
  (require 'dom)
  (let* ((arxiv-id (kris/arxiv-normalize-id input))
         (url (format "https://export.arxiv.org/api/query?id_list=%s" arxiv-id))
         (pdf-url (format "https://arxiv.org/pdf/%s" arxiv-id)))
    (unless (file-directory-p pdfdir) (user-error "PDF library does not exist: %s" pdfdir))
    (unless (file-directory-p (file-name-directory (expand-file-name bibfile)))
      (user-error "Bibliography directory does not exist: %s" bibfile))
    (message "Fetching arXiv:%s..." arxiv-id)
    (url-retrieve url #'kris/arxiv-fetch-callback (list arxiv-id pdf-url bibfile pdfdir))))

(defun kris/reformat-bib-library (&optional filename)
  "Format a selected bibliography with rebiber, then biber if it succeeds."
  (interactive (list (completing-read "Bibfile: " kris/bib-libraries nil t nil nil kris/main-bib-library)))
  (setq filename (expand-file-name (or filename kris/main-bib-library)))
  (dolist (program '("rebiber" "biber"))
    (unless (executable-find program) (user-error "%s is not installed" program)))
  (unless (file-readable-p filename) (user-error "Cannot read %s" filename))
  (when-let ((buffer (find-buffer-visiting filename)))
    (when (buffer-modified-p buffer) (user-error "Save %s before reformatting" filename)))
  (let ((quoted (shell-quote-argument filename)))
    (async-shell-command
     (format "rebiber -i %s && biber --tool --output_align --output_indent=2 --output_fieldcase=lower --output_file=%s %s"
             quoted quoted quoted)
     "*bib-reformat*")))

;; Keybinding for elfeed - press 'a' to add arXiv paper
(map! :after elfeed
      :map elfeed-show-mode-map
      :n "a" #'kris/elfeed-arxiv-to-library)

;; ============================================================================
;; org-ref - Bibliography management
;; ============================================================================
(use-package! org-ref
  :after org
  :config
  (setq bibtex-completion-bibliography kris/bib-libraries
        bibtex-completion-library-path kris/pdf-library-paths
        bibtex-completion-notes-path kris/bib-notes-dir
        bibtex-dialect 'biblatex))

;; ============================================================================
;; org-roam-bibtex - Link notes to bibliography entries
;; ============================================================================
(use-package! org-roam-bibtex
  :after org-roam
  :config
  (require 'org-ref)
  (org-roam-bibtex-mode 1)

  (setq orb-preformat-keywords '("citekey" "title" "url" "author-or-editor" "keywords" "file")
        orb-process-file-keyword t
        orb-file-field-extensions '("pdf"))

  ;; Both ORB and Citar use this template; neither should fall back to .org
  ;; files or a separate references/ directory.
  (add-to-list 'org-roam-capture-templates
               `("r" "bibliography reference" plain "%?"
                 :target (file+head ,(expand-file-name "${citekey}.md" kris/notes-directory) "")
                 :unnarrowed t)))

(after! citar-org-roam
  (setq citar-org-roam-subdir nil
        citar-org-roam-capture-template-key "r")
  (advice-add 'citar-org-roam--make-info-plist :filter-return #'kris/slipbox-citar-info))

(after! org-noter
  ;; PDF annotations require Org, but their notes still belong in the slipbox.
  (setq org-noter-notes-search-path (list kris/notes-directory))
  (add-hook 'org-noter-find-additional-notes-functions
            #'kris/slipbox-document-notes-file))

;; ============================================================================
;; Citar - Enhanced citation management
;; ============================================================================
(after! citar
  (setq citar-bibliography kris/bib-libraries
        citar-library-paths kris/pdf-library-paths
        citar-notes-paths (list kris/bib-notes-dir)
        citar-file-extensions '("pdf" "org" "md"))

  ;; Citar's file backend uses this variable (the old name was ignored).
  (setq citar-file-open-note-function #'orb-citar-edit-note)

  ;; Open PDFs externally with zathura by default
  (setq citar-file-open-functions
        '(("pdf" . (lambda (file) (start-process "zathura" nil "zathura" file)))
          (t . find-file))))

;; Function to open PDF inside Emacs with pdf-tools
(defun kris/citar-open-pdf-in-emacs ()
  "Open a PDF from the bibliography inside Emacs using pdf-tools."
  (interactive)
  (let ((citar-file-open-functions '(("pdf" . find-file) (t . find-file))))
    (citar-open-files)))

;; ============================================================================
;; Zotero Integration via zotxt
;; ============================================================================
(use-package! org-zotxt
  :commands org-zotxt-insert-reference-link
  :hook (org-mode . org-zotxt-mode))

;; ============================================================================
;; Research Keybindings
;; ============================================================================
(map! :leader
      (:prefix ("r" . "research")
       :desc "Import arXiv paper" "a" #'kris/arxiv-to-library
       :desc "Insert Zotero reference" "z" #'org-zotxt-insert-reference-link
       :desc "Insert citation" "c" #'citar-insert-citation
       :desc "Open PDF (zathura)" "p" #'citar-open-files
       :desc "Open PDF (emacs)" "P" #'kris/citar-open-pdf-in-emacs
       :desc "Open notes" "n" #'citar-open-notes
       :desc "Reformat bibliography" "r" #'kris/reformat-bib-library
       :desc "Search bibliography" "s" #'citar-open))
