;;; init-lisp.el --- Emacs Lisp：写配置文件用 -*- lexical-binding: t -*-
;;; Commentary:
;; 补全不需要 LSP：Emacs 本身就知道所有函数和变量，corfu 直接用。
;;; Code:

(defun my/elisp-format ()
  "按 Emacs 自带的规则重新缩进整个 buffer。"
  (indent-region (point-min) (point-max)))

(add-hook 'emacs-lisp-mode-hook
          (lambda () (setq my/format-function #'my/elisp-format)))

(provide 'init-lisp)
;;; init-lisp.el ends here
