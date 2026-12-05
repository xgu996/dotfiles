;;; init-python.el --- Python：pyright 补全，isort + black 格式化 -*- lexical-binding: t -*-
;;; Commentary:
;; 工具选择照 nvim（lua/config/lsp.lua 用 pyright，lua/plugins/conform.lua 用 isort + black）。
;; Purcell 用 ruff，本机没装，所以不照他。
;;; Code:

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((python-mode python-ts-mode) "pyright-langserver" "--stdio")))

(add-hook 'python-mode-hook #'my/eglot-ensure-in-project) ; 项目里的 .py 自动连接 pyright

;; 定义 isort-buffer、black-buffer 等命令（写法照 Purcell 的 init-python.el）
(reformatter-define isort :program "isort" :args '("-"))
(reformatter-define black :program "black" :args '("-"))

(defun my/python-format ()
  "先整理 import 顺序，再按 black 排版（和 nvim 一样）。"
  (isort-buffer)
  (black-buffer))

(add-hook 'python-mode-hook
          (lambda () (setq my/format-function #'my/python-format)))

(provide 'init-python)
;;; init-python.el ends here
