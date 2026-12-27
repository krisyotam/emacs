;;; slipbox.el --- Slipbox paths, captures and Markdown nodes -*- lexical-binding: t; -*-

;; Existing mirrored pages use Roam's manifest.  Emacs-created pages keep their
;; titles and references in a separate sidecar; note bodies stay plain Markdown.
(defvar kris/slipbox-manifest-stamp nil)
(defvar kris/slipbox-manifest-pages (make-hash-table :test #'equal))
(defvar-local kris/slipbox-pending-page nil)

(defun kris/slipbox-read-manifest (file)
  "Read FILE, or return a new empty manifest if it does not exist."
  (if (file-exists-p file)
      (with-temp-buffer
        (insert-file-contents file)
        (json-parse-buffer :object-type 'hash-table :array-type 'list
                           :null-object nil :false-object nil))
    (let ((data (make-hash-table :test #'equal)))
      (puthash "version" 1 data)
      (puthash "pages" (make-hash-table :test #'equal) data)
      data)))

(defun kris/slipbox-page-info ()
  "Return the manifest entry for the current note, including its ID."
  (when-let ((file (buffer-file-name (buffer-base-buffer))))
    (let* ((manifests (mapcar (lambda (name)
                              (expand-file-name name kris/notes-directory))
                            '(".config/emacs-manifest.json"
                              ".config/roam-manifest.json")))
           (stamp (mapcar (lambda (path)
                            (let ((attrs (file-attributes path)))
                              (list path (file-attribute-modification-time attrs)
                                    (file-attribute-size attrs)))) manifests)))
      (unless (equal stamp kris/slipbox-manifest-stamp)
        (let ((pages (make-hash-table :test #'equal)))
          (dolist (manifest manifests)
            (maphash
             (lambda (id page)
               (when-let ((path (gethash "path" page)))
                 (let* ((file (file-truename (expand-file-name path kris/notes-directory)))
                        (local (gethash file pages)))
                   (when local
                     (setq page (copy-hash-table page))
                     (puthash "refs" (delete-dups (append (gethash "refs" local)
                                                         (gethash "refs" page))) page))
                   (puthash "id" id page)
                   (puthash file page pages))))
             (gethash "pages" (kris/slipbox-read-manifest manifest))))
          (setq kris/slipbox-manifest-pages pages
                kris/slipbox-manifest-stamp stamp)))
      (gethash (file-truename file) kris/slipbox-manifest-pages))))

(defun kris/slipbox-manifest-page ()
  "Return (ID . TITLE) for the current note, if it has a manifest entry."
  (when-let ((page (kris/slipbox-page-info)))
    (cons (gethash "id" page) (gethash "title" page))))

(defun kris/slipbox-buffer-p ()
  "Whether this buffer visits a Markdown file in the slipbox."
  (when-let ((file (buffer-file-name (buffer-base-buffer))))
    (and (string-equal (file-name-extension file) "md")
         (file-in-directory-p file kris/notes-directory))))

(defun kris/md-roam-manifest-id (original)
  "Read the note ID without adding metadata to its body."
  (or (car (kris/slipbox-manifest-page)) (funcall original)
      (when (and (kris/slipbox-buffer-p)
                 (equal (file-name-directory (file-truename (buffer-file-name)))
                        kris/notes-directory)
                 (not (equal (file-name-nondirectory (buffer-file-name)) "README.md")))
        (concat "slipbox:" (secure-hash 'sha256
                                      (file-relative-name (buffer-file-name)
                                                          kris/notes-directory))))))

(defun kris/md-roam-manifest-title (original)
  "Read the title from a sidecar, pending capture, or Markdown frontmatter."
  (or (plist-get kris/slipbox-pending-page :title)
      (cdr (kris/slipbox-manifest-page)) (funcall original)
      (when (kris/slipbox-buffer-p)
        (replace-regexp-in-string "[-_]" " " (file-name-base (buffer-file-name))))))

(defun kris/slipbox-save-page ()
  "Save pending capture metadata alongside the notes, never inside them."
  (when (and kris/slipbox-pending-page (kris/slipbox-buffer-p)
             (not (bound-and-true-p org-note-abort)))
    (let* ((file (buffer-file-name))
           (manifest (expand-file-name ".config/emacs-manifest.json" kris/notes-directory))
           (data (kris/slipbox-read-manifest manifest))
           (pages (gethash "pages" data))
           (id (md-roam-get-id))
           (page (or (gethash id pages) (make-hash-table :test #'equal))))
      (puthash "path" (file-relative-name file kris/notes-directory) page)
      (puthash "title" (plist-get kris/slipbox-pending-page :title) page)
      (puthash "refs" (vconcat (plist-get kris/slipbox-pending-page :refs)) page)
      (puthash id page pages)
      (make-directory (file-name-directory manifest) t)
      (let ((temp (make-temp-file (concat manifest "."))))
        (unwind-protect
            (progn
              (with-temp-file temp (insert (json-encode data)))
              (rename-file temp manifest t))
          (when (file-exists-p temp) (delete-file temp))))
      (setq kris/slipbox-manifest-stamp nil))))

(defun kris/slipbox-capture-page ()
  "Remember a new capture's title and references until it is saved."
  (when (kris/slipbox-buffer-p)
    (setq-local kris/slipbox-pending-page
                (list :title (or (org-roam-node-title org-roam-capture--node)
                                 (file-name-base (buffer-file-name)))
                      :refs (delete-dups
                             (append (plist-get kris/slipbox-pending-page :refs)
                                     (when-let ((ref (plist-get org-roam-capture--info :ref)))
                                       (list ref))))))
    (add-hook 'before-save-hook #'kris/slipbox-save-page nil t)))

(defun kris/slipbox-ref-add (original ref)
  "Store Markdown references in the sidecar instead of an Org property drawer."
  (if (not (kris/slipbox-buffer-p)) (funcall original ref)
    (with-current-buffer (or (buffer-base-buffer) (current-buffer))
      (setq-local kris/slipbox-pending-page
                (list :title (md-roam-get-title)
                      :refs (delete-dups
                             (append (list ref)
                                     (plist-get kris/slipbox-pending-page :refs)
                                     (gethash "refs" (or (kris/slipbox-page-info)
                                                         (make-hash-table)))))))
      (add-hook 'before-save-hook #'kris/slipbox-save-page nil t)
      (when (file-exists-p (buffer-file-name))
        (kris/slipbox-save-page)
        ;; Only the sidecar changed, so the body hash cannot trigger a refresh.
        (md-roam-db-do-update))
      ref)))

(defun kris/slipbox-insert-refs (&rest _)
  "Index references stored in the local sidecar."
  (when-let* ((page (kris/slipbox-page-info))
              (refs (gethash "refs" page)))
    (dolist (ref refs)
      (save-match-data
        (let* ((linked (string-match org-link-plain-re ref))
               (type (if linked (match-string 1 ref) "cite"))
               (key (if linked (match-string 2 ref) (string-remove-prefix "@" ref))))
          (org-roam-db-query [:insert :or :ignore :into refs :values $v1]
                             (vector (md-roam-get-id) key type)))))))

(defun kris/slipbox-follow-wiki-link (original name &optional other)
  "Open or create a wiki-linked note in the canonical slipbox."
  (if (not (kris/slipbox-buffer-p)) (funcall original name other)
    (if-let ((node (or (org-roam-node-from-title-or-alias name)
                       (org-roam-node-from-id name))))
        (org-roam-node-visit node other)
      (org-roam-capture-
       :node (org-roam-node-create :title name)
       :templates (list (assoc "d" org-roam-capture-templates))
       :props '(:finalize find-file)))
    t))

(defun kris/slipbox-markdown-setup ()
  "Give slipbox buffers consistent wiki links and capture paths."
  (when (kris/slipbox-buffer-p)
    (setq-local markdown-enable-wiki-links t
                markdown-link-space-sub-char "-"
                default-directory kris/notes-directory)
    (add-hook 'markdown-follow-link-functions #'kris/slipbox-follow-file-link nil t)))

(defun kris/slipbox-follow-file-link (url)
  "Open or capture a missing Markdown link target in the slipbox root."
  (when (and (kris/slipbox-buffer-p)
             (not (string-match-p "\\`[[:alpha:]][[:alnum:]+.-]*:" url)))
    (let* ((path (url-unhex-string (car (split-string url "[#?]"))))
           (file (expand-file-name path default-directory)))
      (when (and (string-equal (file-name-extension path) "md")
                 (not (file-exists-p file)))
        (let ((root-file (expand-file-name (file-name-nondirectory path) kris/notes-directory)))
          (if (file-exists-p root-file)
              (find-file root-file)
            (org-roam-capture-
             :node (org-roam-node-create
                    :title (or (nth 2 (markdown-link-at-pos (point)))
                               (file-name-base path)))
             :templates `(("d" "linked note" plain "%?"
                            :target (file+head ,root-file "")
                            :unnarrowed t))
             :props '(:finalize find-file))))
        t))))

(defun kris/slipbox-daily-file ()
  "Return today's Markdown note in the slipbox root."
  (expand-file-name (format-time-string "%Y-%m-%d.md") kris/notes-directory))

(defun kris/slipbox-document-notes-file (document)
  "Return the slipbox path for DOCUMENT's native Org annotations."
  (expand-file-name (concat (file-name-base document) ".org") kris/notes-directory))

(defun kris/slipbox-org-capture-target ()
  "Capture a named Markdown note from the regular Org capture menu."
  (let* ((title (string-trim (read-string "Note title: ")))
         (_ (when (string-empty-p title) (user-error "A note needs a title")))
         (node (org-roam-node-create :title title))
         (file (expand-file-name (concat (org-roam-node-slug node) ".md")
                                 kris/notes-directory)))
    (set-buffer (org-capture-target-buffer file))
    (setq-local kris/slipbox-pending-page (list :title title))
    (add-hook 'before-save-hook #'kris/slipbox-save-page nil t)
    (goto-char (point-max))))

(defun kris/slipbox-citar-info (info)
  "Share the same citekey placeholder between Citar and ORB."
  (plist-put info :citekey (plist-get info :citar-citekey)))

(defun kris/slipbox-entry-get (original pom property &rest args)
  "Use sidecar metadata when Org capture asks for Markdown properties."
  (if (not (kris/slipbox-buffer-p)) (apply original pom property args)
    (pcase property
      ("ID" (md-roam-get-id))
      ("ROAM_REFS" (string-join (gethash "refs" (or (kris/slipbox-page-info)
                                                    (make-hash-table))) " ")))))

(defun kris/slipbox-slug (slug)
  "Use the notes site's hyphenated filenames for new captures."
  (if (string-empty-p slug)
      (concat "note-" (substring (org-id-new) 0 8))
    (replace-regexp-in-string "_" "-" slug)))

(advice-add 'md-roam-get-id :around #'kris/md-roam-manifest-id)
(advice-add 'md-roam-get-title :around #'kris/md-roam-manifest-title)
(advice-add 'org-roam-ref-add :around #'kris/slipbox-ref-add)
(advice-add 'md-roam-db-insert-refs :after #'kris/slipbox-insert-refs)
(advice-add 'org-entry-get :around #'kris/slipbox-entry-get)
(advice-add 'org-roam-node-slugify :filter-return #'kris/slipbox-slug)
(add-hook 'org-roam-capture-new-node-hook #'kris/slipbox-capture-page)
(add-hook 'markdown-mode-hook #'kris/slipbox-markdown-setup)

;;; slipbox.el ends here
