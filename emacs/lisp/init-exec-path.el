;;; init-exec-path.el --- PATH：让 Emacs 找到 latex、rg 等程序 -*- lexical-binding: t -*-
;;; Commentary:
;; 从 Dock 启动的 Emacs 看不到 shell 里的 PATH，找不到 latex、rg。
;; 启动时从登录 shell 读一次 PATH，只在 macOS 图形界面里做。
;;; Code:

(use-package exec-path-from-shell
  :ensure t
  :if (memq window-system '(mac ns))
  :config
  (exec-path-from-shell-initialize))

(provide 'init-exec-path)
;;; init-exec-path.el ends here
