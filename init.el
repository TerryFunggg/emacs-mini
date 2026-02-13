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


;; Fix clipboard in terminal mode
(when (and (not (display-graphic-p))
	   (executable-find "xclip"))
  (setq select-enable-clipboard t)

  (defun my/clipboard-copy (text)
    (let ((process-connection-type nil))
      (let ((proc (start-process "xclip" "*Messages*" "xclip" "-quiet" "-selection" "clipboard")))
	(process-send-string proc text)
	(process-send-eof proc))))

  (setq interprogram-cut-function 'my/clipboard-copy)

  (setq interprogram-paste-function
	(lambda ()
	  (shell-command-to-string "xclip -o -selection clipboard"))))

(setq inhibit-startup-screen t)
