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

;; 关掉当前标签左边、右边或其余的所有标签（nvim 的 BufferLineCloseLeft/Right/Others）。
;; 只动标签栏上这一组，别的组和 *Messages* 这类 buffer 不受影响；有未保存改动的会照常询问。
;; 不用 centaur-tabs 自带的 `centaur-tabs-kill-other-buffers-in-current-group'：它逐个进入所有 buffer
;; 重新查分组，关掉一个后没刷新缓存，接着就报 "Reading from killed buffer"（2026-12-07 用 20260128 版实测）。
(defun my/centaur-tabs-kill-side (side)
  "关掉当前标签组里 SIDE（`left'、`right' 或 `others'）的所有标签。"
  (let* ((bufs (centaur-tabs-tab-values (centaur-tabs-current-tabset t)))
         (pos (seq-position bufs (current-buffer))))
    (when pos
      (mapc #'kill-buffer (pcase side
                            ('left   (seq-take bufs pos))
                            ('right  (seq-drop bufs (1+ pos)))
                            ('others (remq (current-buffer) bufs))))
      ;; 和 centaur-tabs 自己关标签（`centaur-tabs-buffer-close-tab'）一样：先刷新分组，再刷新显示
      (centaur-tabs-buffer-update-groups)
      (centaur-tabs-display-update))))

(defun my/centaur-tabs-kill-left ()
  "关掉当前标签左边的所有标签。"
  (interactive)
  (my/centaur-tabs-kill-side 'left))

(defun my/centaur-tabs-kill-right ()
  "关掉当前标签右边的所有标签。"
  (interactive)
  (my/centaur-tabs-kill-side 'right))

(defun my/centaur-tabs-kill-others ()
  "关掉这一排里除当前标签以外的所有标签。"
  (interactive)
  (my/centaur-tabs-kill-side 'others))

(provide 'init-tabs)
;;; init-tabs.el ends here
