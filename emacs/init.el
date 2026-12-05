;;; init.el --- 我的 Emacs 配置：按顺序加载 lisp/ 里的各个模块  -*- lexical-binding: t; -*-
;;; Commentary:
;; 结构照 Purcell 的 emacs.d：init.el 只管加载顺序，设置都在 lisp/init-*.el 里，
;; 每个文件管一件事，末尾用 (provide 'init-xxx) 报到。
;; 拆分前的单文件版本备份在 ~/brain_reset/emacs-backup/init.el.bak-split。
;; 本文件、early-init.el、lisp/ 实际放在 ~/dotfiles/emacs/（git 管理），由 dotbot 链接到 ~/.emacs.d。
;; 插件（elpa/）、缓存、custom.el、历史记录留在 ~/.emacs.d，不进 git。
;;; Code:

;; 模块都放在 ~/.emacs.d/lisp/ 里，加进搜索路径，require 才找得到
(add-to-list 'load-path (expand-file-name "lisp" user-emacs-directory))

;; Emacs 自动生成的 custom-set-* 写到 custom.el，不再塞进 init.el
(setq custom-file (locate-user-emacs-file "custom.el"))

(require 'init-elpa)          ; 包管理：MELPA
(require 'init-exec-path)     ; PATH：找到 latex、rg
(require 'init-gui-frames)    ; 启动画面、工具栏、弹窗规则
(require 'init-editing-utils) ; 自动重读文件、Esc、which-key
(require 'init-themes)        ; 字体、catppuccin 主题
(require 'init-tabs)          ; 顶部标签栏 centaur-tabs
(require 'init-modeline)      ; 状态栏、留白（必须在 init-evil 之前）
(require 'init-evil)          ; Vim 键位、leader 键、分屏
(require 'init-windows)       ; Shift+方向键切窗口
(require 'init-recentf)       ; 最近打开的文件
(require 'init-minibuffer)    ; vertico、orderless、marginalia、consult
(require 'init-treemacs)      ; 目录树
(require 'init-misc)          ; 其他文件类型：dotfiles 里没有点开头的 zshrc 等
(require 'init-corfu)         ; 打字时弹出补全，合并 LSP / 片段 / 单词 / 路径
(require 'init-snippets)      ; 代码片段 yasnippet
(require 'init-eglot)         ; LSP：eglot 的通用设置
(require 'init-lisp)          ; Emacs Lisp
(require 'init-python)        ; Python：pyright、isort + black
(require 'init-cc)            ; C/C++：clangd、clang-format
(require 'init-pdf)           ; 在 Emacs 里看 PDF：pdf-tools
(require 'init-tex)           ; LaTeX：AUCTeX、texlab、tex-fmt-merge、PDF 双向跳转

(when (file-exists-p custom-file)
  (load custom-file))

(provide 'init)
;;; init.el ends here
