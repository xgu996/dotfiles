;;; init-corfu.el --- 打字时弹出补全（对应 nvim 的 blink-cmp） -*- lexical-binding: t -*-
;;; Commentary:
;; 照 Purcell 的 init-corfu.el。候选从哪里来：有 LSP 的语言由 eglot 提供，
;; Emacs Lisp 由 Emacs 自己提供。
;; 他还把 completion-category-overrides 设成 nil，这里不照搬：
;; init-minibuffer.el 里找文件用 basic partial-completion，要保留。
;;; Code:

(setq tab-always-indent 'complete)  ; Tab 先缩进；已经缩进好了，再按就补全
(setq completion-cycle-threshold 4) ; 候选不超过 4 个时，Tab 直接轮换，不弹列表

(use-package corfu
  :ensure t
  :init
  (setq corfu-auto t)                   ; 打字时自动弹出，不用按键
  (setq corfu-quit-no-match 'separator) ; 没有匹配就收起（除非正在用空格分隔多个词过滤）
  (setq corfu-auto-prefix 2)            ; 打 2 个字就弹（默认 3）
  (setq corfu-auto-delay 0.1)           ; 停 0.1 秒就弹（默认 0.2）
  :config
  (global-corfu-mode 1)
  (corfu-popupinfo-mode 1))             ; 候选旁边显示文档

;; ---- 补全来源：照 nvim blink-cmp 的 lsp / path / snippets / buffer ----
;; cape 把几个来源合成一个（cape-capf-super），候选一起列出。
;; 文件路径（cape-file）单独放在最前：它只在光标前的文字含 / 时才接手（如 "~/dotf"），
;; 其余时候让给后面的合并来源。放在后面不行：合并来源即使没候选也会先应答，轮不到它。
(use-package cape
  :ensure t
  :demand t)

(defun my/yasnippet-capf ()
  "同 yasnippet-capf，但紧跟在 # 后面时不提供片段。
C/C++ 的片段自带 #（如 #include \"$1\"），而补全只替换 # 后面的词，
打 #inc 选片段会变成 ##include \"\"。这时 clangd 自己会给 #include。"
  (unless (eq (char-before (save-excursion (skip-syntax-backward "w_") (point))) ?#)
    (yasnippet-capf)))

(defun my/capf-setup (&optional main)
  "当前 buffer 的补全来源：文件路径；MAIN（LSP 或 Emacs Lisp）+ 代码片段 + 用过的单词。"
  (setq-local completion-at-point-functions
              (list #'cape-file
                    (apply #'cape-capf-super
                           (delq nil (list main #'my/yasnippet-capf #'cape-dabbrev))))))

;; 没有 LSP 的文件（散落的 .py、.tex 等）：文件路径；片段 + 用过的单词
(setq-default completion-at-point-functions
              (list #'cape-file
                    (cape-capf-super #'my/yasnippet-capf #'cape-dabbrev)))

;; eglot 连上以后：LSP + 片段 + 用过的单词
(add-hook 'eglot-managed-mode-hook
          (lambda ()
            (when (eglot-managed-p)
              (my/capf-setup #'eglot-completion-at-point))))

;; Emacs Lisp：Emacs 自己的补全 + 片段 + 用过的单词
(add-hook 'emacs-lisp-mode-hook
          (lambda () (my/capf-setup #'elisp-completion-at-point)))

(provide 'init-corfu)
;;; init-corfu.el ends here
