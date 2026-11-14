(require 'corfu)
(setq corfu-auto t
      corfu-auto-delay 0.1
      corfu-auto-prefix 1
      corfu-preview-current nil)

(global-corfu-mode)

;; eglot configs
(require 'eglot)
(setq eglot-autoshutdown               t     ; kill server when buffer closes
      eglot-send-changes-idle-time     0.3   ; fast sync
      ;; eglot-ignored-server-capabilities '(:documentHighlightProvider
      ;;                                      :foldingRangeProvider
      ;;                                      :inlayHintProvider)  
      eglot-events-buffer-size         200000   ; bigger log if debugging
      eglot-auto-display-help-for-help-section nil
      eldoc-echo-area-prefer-doc-buffer t
      eldoc-echo-area-use-multiline-p nil
      eglot-autoshutdown t
      )

(setq eglot-inlay-hints-mode t
      eglot-stay-out-of '(company))


(with-eval-after-load 'eglot
  (define-key eglot-mode-map (kbd "M-.")     #'xref-find-definitions)
  (define-key eglot-mode-map (kbd "M-,")     #'xref-go-back)
  (define-key eglot-mode-map (kbd "M-/")     #'xref-find-references)
  (define-key eglot-mode-map (kbd "C-c h")     #'eldoc-doc-buffer)
)
