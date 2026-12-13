(package-initialize)

;; Set global config values
(setq my-temp-dir "~/.emacs.d/templates/")

;; Load package
(let* ((dir (expand-file-name "extra" user-emacs-directory))
      (default-directory dir))
(when (file-directory-p dir)
  (add-to-list 'load-path dir)
  (normal-top-level-add-subdirs-to-load-path)))

;; Load package configs
(let ((after (expand-file-name "after" user-emacs-directory)))
  (dolist (pkg '(
                 "helper" "emacs" "dired" "org" "template"
                 "eglot" "python" "web" "cc"
                 ))
    (load (concat after "/" pkg ".el") nil 'nomessage)
    ))

(require 'exec-path-from-shell)
(setq exec-path-from-shell-arguments '("-l" "-i"))
(exec-path-from-shell-initialize)

(when (eq system-type 'darwin)
		(setq mac-command-modifier 'super)
		(setq mac-option-modifier 'meta)
		(setq mac-control-modifier 'control))


;; ============================================================================
;; Clipboard in terminal mode
;; ============================================================================
(defun my/clipboard-copy (text &optional _push)
  "Send TEXT to the system pasteboard/clipboard."
  (let ((process-connection-type nil))        ; pipe: no pty newline mangling
    (let ((proc (if (eq system-type 'darwin)
                    (start-process "pbcopy" nil "pbcopy")
                  (start-process "xclip" nil "xclip" "-quiet" "-selection" "clipboard"))))
      (process-send-string proc text)
      (process-send-eof proc))))

(defun my/clipboard-paste ()
  "Return the system clipboard contents, or nil when empty/unchanged."
  (let* ((default-directory temporary-file-directory)  ; never inherit a TRAMP dir
         (text (ignore-errors
                 (shell-command-to-string
                  (if (eq system-type 'darwin)
                      "pbpaste"
                    "xclip -o -selection clipboard")))))
    (unless (or (null text)
                (string-empty-p text)
                (equal text (car kill-ring)))     ; avoid duplicate kills on C-y
      text)))

(unless (display-graphic-p)
  (when (or (eq system-type 'darwin) (executable-find "xclip"))
    (setq select-enable-clipboard   t
          interprogram-cut-function   #'my/clipboard-copy
          interprogram-paste-function #'my/clipboard-paste)))

(setq inhibit-startup-screen t)
