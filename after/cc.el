;;; cc.el --- C/C++ configuration  -*- lexical-binding: t; -*-

;; =============================================================================
;; File types
;; =============================================================================
(dolist (re '("\\.ipp\\'" "\\.tpp\\'" "\\.inl\\'" "\\.cppm\\'" "\\.ixx\\'"))
  (add-to-list 'auto-mode-alist (cons re #'c++-mode)))

;; =============================================================================
;; Indentation
;; =============================================================================
(defun my/cc-style (style)
  "Apply STYLE plus personal overrides in the current C/C++ buffer."
  (c-set-style style)
  (setq-local c-basic-offset   4
              tab-width        4
              indent-tabs-mode nil
              fill-column      100))

(add-hook 'c-mode-hook   (lambda () (my/cc-style "linux")))
(add-hook 'c++-mode-hook (lambda () (my/cc-style "stroustrup")))

(defun my/cc-common-hook ()
  "Shared setup for C, C++, ObjC and Java buffers."
  (subword-mode 1)                       ; camelCase / snake_case navigation
  (when (executable-find "clangd")
    (eglot-ensure)))

(add-hook 'c-mode-common-hook #'my/cc-common-hook)

;; =============================================================================
;; clangd
;; `--fallback-style' only applies when the project has no .clang-format.
;; =============================================================================
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((c-mode c-ts-mode c++-mode c++-ts-mode objc-mode)
                 . ("clangd"
                    "--function-arg-placeholders=0"
                    "--fallback-style=Stroustrup"
                    "--log=error"))))

;; =============================================================================
;; Format on save (clangd / clang-format)
;; =============================================================================
(defun my/cc-format-on-save ()
  "Format the buffer through clangd, when it is connected."
  (when (and (eglot-managed-p)
             (eglot-server-capable :documentFormattingProvider))
    (eglot-format-buffer)))

(add-hook 'c-mode-common-hook
          (lambda ()
            (add-hook 'before-save-hook #'my/cc-format-on-save nil t)))

;; =============================================================================
;; Build
;; =============================================================================
(defun my/compile-c-project ()
  "Save the buffer and build the enclosing project."
  (interactive)
  (when (buffer-file-name) (save-buffer))
  (let* ((makefile (locate-dominating-file default-directory "Makefile"))
         (root (or makefile
                   (ignore-errors (project-root (project-current)))
                   default-directory))
         (default-directory root))
    (compile (if makefile "make" (read-string "Compile command: " "make")))))

(with-eval-after-load 'cc-mode
  (define-key c-mode-base-map (kbd "C-c C-b") #'my/compile-c-project))

;; Build output at the bottom instead of stealing the current window
(with-eval-after-load 'compile
  (setq compilation-scroll-output 'first-error
        compilation-always-kill t)
  (add-to-list 'display-buffer-alist
               '("\\*compilation\\*"
                 (display-buffer-reuse-window display-buffer-in-side-window)
                 (side . bottom) (slot . 0) (window-height . 0.3))))
