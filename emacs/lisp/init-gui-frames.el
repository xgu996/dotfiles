;;; init-gui-frames.el --- 窗口与启动画面、弹窗规则 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; ---- 弹窗规则 ----
(setq warning-minimum-level :error)         ; *Warnings* 只在出现错误时弹出，警告照常记录但不弹
(add-to-list 'display-buffer-alist          ; 装插件时的编译日志不弹窗口（C-x b *Compile-Log* 可查）
             '("\\*Compile-Log\\*" (display-buffer-no-window) (allow-no-window . t)))

;; ---- 启动 ----
(setq inhibit-startup-screen t)     ; 不显示欢迎页，直接进 *scratch*
(setq initial-scratch-message nil)  ; *scratch* 里不放那段注释，真正空白

(tool-bar-mode -1)                  ; 去掉顶部的图标工具栏

(provide 'init-gui-frames)
;;; init-gui-frames.el ends here
