;;; init-modeline.el --- 状态栏与留白 -*- lexical-binding: t -*-
;;; Commentary:
;; 照搬 Prot 2023-06-03 的配置。
;; 出处：github.com/protesilaos/dotfiles 提交 83ed911 的
;;   emacs/.emacs.d/prot-emacs-modules/prot-emacs-modeline.el
;;   emacs/.emacs.d/prot-lisp/prot-modeline.el
;; 组件名把 prot- 改成 my/，其余照原样。
;; 要在 init-evil 之前加载：evil-mode-line-format 必须在 Evil 加载前设好。
;;; Code:

;; 颜色写进 user 主题层：优先级最高，spacious-padding 重算 face 时不会被冲掉，
;; 它也会按这里的紫色画内边距（否则只剩一圈紫色边框）
(custom-theme-set-faces
 'user
 ;; 字体：Iosevka Nerd Font Propo 细体（可选 thin / extra-light / light）
 '(mode-line ((t :background "#4b3897" :foreground "#b4c768"        ; 深紫底；字是底色的反色（255 减去每个分量）
                 :family "Iosevka Nerd Font Propo" :weight thin)))
 '(mode-line-active ((t :background "#4b3897" :foreground "#b4c768"
                        :family "Iosevka Nerd Font Propo" :weight thin)))
 '(mode-line-inactive ((t :background "#313244" :foreground "#a6adc8" ; catppuccin 的深灰和次要文字色
                          :family "Iosevka Nerd Font Propo" :weight thin)))
 '(mode-line-buffer-id ((t :inherit bold :foreground unspecified))))      ; 文件名加粗，颜色跟随状态栏

(defface my/modeline-intense
  '((t :inherit (bold highlight)))
  "Face for intense mode line constructs.")

(setq mode-line-defining-kbd-macro
      (propertize " KMacro " 'face 'my/modeline-intense))

(defvar my/modeline-modes
  (list (propertize "%[" 'face 'error)
        `(:propertize ("" mode-name)
                      mouse-face mode-line-highlight
                      local-map ,mode-line-major-mode-keymap)
        '("" mode-line-process)
        (propertize "%]" 'face 'error)
        " ")
  "只显示主模式，不列次要模式。")

(defvar my/modeline-align-right
  '(:eval (propertize
           " " 'display
           `((space :align-to
                    (- (+ right right-fringe right-margin)
                       ,(string-width
                         (format-mode-line mode-line-misc-info)))))))
  "把后面的内容推到最右边。")

(defvar my/modeline-kbd-macro
  '(:eval (when (and defining-kbd-macro (mode-line-window-selected-p))
            mode-line-defining-kbd-macro))
  "录制宏时，只在当前窗口显示 KMacro。")

(defvar my/modeline-flymake
  '(:eval (when (bound-and-true-p flymake-mode)
            flymake-mode-line-format))
  "打开 flymake 时显示诊断数。")

(defvar my/modeline-misc-info
  '(:eval
    (when (mode-line-window-selected-p)
      mode-line-misc-info))
  "杂项信息（时间等），只在当前窗口显示。")

;; 不标记为 risky，状态栏里的 :eval 不会执行
(dolist (construct '( my/modeline-modes my/modeline-align-right
                      my/modeline-kbd-macro my/modeline-flymake
                      my/modeline-misc-info))
  (put construct 'risky-local-variable t))

(setq mode-line-percent-position '(-3 "%p"))            ; Top/23% 补齐成 3 个字符宽
(setq mode-line-position-column-line-format '("%l,%c")) ; 写成 13,51
(setq mode-line-compact nil)
(setq evil-mode-line-format '(before . mode-line-mule-info)) ; Evil 状态标记放在 U:--- 左边（要写在 Evil 加载之前）

(setq-default mode-line-format
              '("%e"
                my/modeline-kbd-macro
                " "
                mode-line-mule-info
                mode-line-modified
                mode-line-remote
                " "
                mode-line-buffer-identification
                " "
                mode-line-position
                my/modeline-modes
                my/modeline-flymake
                " "
                (vc-mode vc-mode)
                " "
                my/modeline-align-right
                my/modeline-misc-info))

(column-number-mode 1)
(setq display-time-format "%a %e %b, %H:%M ") ; 时间格式：Sat 3 Jun, 17:45（末尾留一个空格，照原配置）
(setq display-time-interval 60)               ; 每 60 秒刷新一次
(setq display-time-default-load-average nil)  ; 不显示系统负载数字
(display-time-mode 1)

;; 留白：窗口四周、窗口之间、状态栏都加内边距（Prot 的 spacious-padding，数值照官方手册）
;; 要放在上面的配色之后：它按状态栏当前的背景色来画内边距
(use-package spacious-padding
  :ensure t
  :config
  (setq spacious-padding-widths
        '( :internal-border-width 0               ; 窗口四周的外边距：0 = 贴边
           :header-line-width 4
           :mode-line-width 0                     ; 状态栏上下的内边距：0 = 不加，色带只和文字一样高
           :custom-button-width 3
           :tab-width 4
           :right-divider-width 1                 ; 左右窗口之间的空隙：1 = 一条细线
           :scroll-bar-width 8
           :fringe-width 8))
  (spacious-padding-mode 1)
  (global-set-key (kbd "<f8>") #'spacious-padding-mode)) ; F8 开关留白，方便对比

(provide 'init-modeline)
;;; init-modeline.el ends here
