;;; init-eglot.el --- LSP：用 Emacs 自带的 eglot 连接语言服务器 -*- lexical-binding: t -*-
;;; Commentary:
;; 照 Purcell 的 init-eglot.el。每种语言用哪个服务器、何时启动，写在各自的
;; init-python.el、init-cc.el、init-tex.el 里。
;; 和他不同的一点：他不自动启动 eglot（要用时 M-x eglot），这里照 nvim 的习惯，
;; 打开文件就自动连接（各语言文件里的 eglot-ensure）。
;;; Code:

(setq-default eglot-extend-to-xref t)   ; 跳进库的源码以后，在那里还能继续跳转

;; 不记录和服务器的通信日志。默认每条消息都完整写进 *EGLOT events*（上限 2MB），
;; 打字时每个键都要记一次，拖慢响应。要排查 LSP 问题时把 :size 改回 2000000。
(setq eglot-events-buffer-config '(:size 0 :format full))

;; 只监视项目里的文件变化。默认 t 时，pyright 会让 Emacs 连 anaconda 库目录也一起监视，
;; macOS 上文件句柄耗尽（file-notify-error "no file descriptor left"），pyright 随即退出。
;; 2026-12-04 batch 实测：设为 nil 后 pyright 不再退出。不是 Purcell 的设置。
(setq eglot-watch-files-outside-project-root nil)

;; 只在真正的项目（git 仓库等）里自动启动。Purcell 干脆不自动启动；这里折中。
;; 2026-12-04 的卡死：~/test.py 不在任何项目里，eglot 把整个 ~ 当成临时项目，
;; pyright 要求监视全部文件，eglot 就在 ~ 里跑 find 列文件，界面卡住。
;; 散落的文件里也不要手动 M-x eglot，同样会把所在文件夹当成项目。
(defun my/eglot-ensure-in-project ()
  "文件在项目里才自动启动 eglot；散落的文件（比如 ~ 下的）不启动。"
  (when (project-current)
    (eglot-ensure)))

(with-eval-after-load 'eglot
  ;; 有可用的代码操作（自动修复等）时，在提示里显示一个 ✓
  ;; Emacs 31 自带的 eglot 是 1.24，走下面的 else 分支
  (if (boundp 'refactor-indicator)
      (setq refactor-indicator "✓"
            refactor-indications '(eldoc-hint))
    (setq eglot-code-action-indicator "✓"
          eglot-code-action-indications '(eldoc-hint mode-line))))

;; 关掉服务器给的语义高亮，颜色交给主题，和其他文件一致
(defun my/disable-eglot-semantic-tokens ()
  (eglot-semantic-tokens-mode -1))
(add-hook 'eglot-managed-mode-hook #'my/disable-eglot-semantic-tokens)

(use-package consult-eglot                  ; M-x consult-eglot-symbols：搜整个项目里的函数、类
  :ensure t
  :after (consult eglot))

(provide 'init-eglot)
;;; init-eglot.el ends here
