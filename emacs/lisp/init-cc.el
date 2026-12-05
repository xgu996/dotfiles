;;; init-cc.el --- C / C++：clangd 补全，clang-format 格式化 -*- lexical-binding: t -*-
;;; Commentary:
;; Purcell 没有 C/C++ 配置，这里照 nvim 的 lua/config/lsp.lua 和 lua/plugins/conform.lua。
;;; Code:

;; clangd 选择顺序和 nvim 一样：Homebrew llvm > Mason > PATH
;; （nvim 注释：Mason 的 21.1.0 在 arm64 上可能崩溃，Apple 自带的旧版处理 C++20 concepts 会段错误）
(defvar my/clangd-program
  (or (seq-find #'file-executable-p
                (list "/opt/homebrew/opt/llvm/bin/clangd"
                      (expand-file-name "~/.local/share/nvim/mason/bin/clangd")))
      "clangd")
  "实际使用的 clangd。")

(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               `((c-mode c++-mode c-ts-mode c++-ts-mode)
                 ,my/clangd-program
                 "--background-index"
                 "--clang-tidy"
                 "--header-insertion=iwyu"
                 "--completion-style=detailed"
                 "--function-arg-placeholders"
                 "--fallback-style=llvm")))

(add-hook 'c-mode-hook #'my/eglot-ensure-in-project)
(add-hook 'c++-mode-hook #'my/eglot-ensure-in-project)

;; --style=file：往上找项目的 .clang-format；找不到用 Google（照 nvim conform.lua）
;; --assume-filename：内容从标准输入传进去，告诉它文件名，它才知道是 C 还是 C++、去哪里找 .clang-format
(reformatter-define clang-format
  :program "clang-format"
  :args (list "--style=file" "--fallback-style=Google"
              (concat "--assume-filename=" (or (buffer-file-name) input-file))))

(dolist (hook '(c-mode-hook c++-mode-hook))
  (add-hook hook (lambda () (setq my/format-function #'clang-format-buffer))))

(provide 'init-cc)
;;; init-cc.el ends here
