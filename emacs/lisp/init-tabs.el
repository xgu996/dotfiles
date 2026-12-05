;;; init-tabs.el --- 顶部标签栏 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package centaur-tabs
  :ensure t
  :init
  (setq centaur-tabs-style "bar")             ; 标签形状：bar / box / rounded / wave / slant
  (setq centaur-tabs-set-bar 'under)          ; 当前标签下方画一条高亮线
  (setq centaur-tabs-set-modified-marker t)   ; 有未保存改动的标签显示一个圆点
  ;; 提前定好这两个符号。否则插件加载时会去检测字体能否显示它们，
  ;; 而这个检测在 Emacs 31 macOS 上偶尔崩溃（见 2026-12-02 的三份崩溃报告）
  (setq centaur-tabs-close-button "×")
  (setq centaur-tabs-modified-marker "●")
  :config
  (centaur-tabs-mode 1))

(provide 'init-tabs)
;;; init-tabs.el ends here
