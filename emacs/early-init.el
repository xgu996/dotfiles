;;; early-init.el --- 在窗口创建之前执行  -*- lexical-binding: t; -*-

;; 窗口一出生就是深色（catppuccin mocha 的背景色和文字色），不再闪白
(add-to-list 'default-frame-alist '(background-color . "#1e1e2e"))
(add-to-list 'default-frame-alist '(foreground-color . "#cdd6f4"))

;; 窗口一出生就没有工具栏，不再先出现再消失导致界面跳动
(add-to-list 'default-frame-alist '(tool-bar-lines . 0))

;; 去掉 macOS 标题栏和红黄绿按钮（要恢复就删掉这一行）
(add-to-list 'default-frame-alist '(undecorated . t))
