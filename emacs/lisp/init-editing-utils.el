;;; init-editing-utils.el --- 日常编辑的小设置 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(global-auto-revert-mode 1)         ; 文件在外面被改了，自动重新读入 buffer
(save-place-mode 1)                 ; 记住每个文件上次光标的位置，重新打开回到那里（PDF 记页码，见 init-pdf.el）
;; 保存时生成的 xxx~ 备份统一放进 ~/.emacs.d/backups/，不散落在各个目录（配置、dotfiles、论文）里
(setq backup-directory-alist `(("." . ,(locate-user-emacs-file "backups"))))
;; 配置文件是链接到 ~/dotfiles（git 仓库）里的；打开时直接跟随链接，不每次都问
(setq vc-follow-symlinks t)

(global-set-key (kbd "<escape>") #'keyboard-escape-quit) ; 单按 Esc 退出
(which-key-mode 1)                  ; 按下前缀键停一下，弹出后续按键提示
(setq-default tab-width 2)          ; Tab 显示2格宽

;; ---- 格式化（对应 nvim 的 conform）----
;; 照 Purcell：用 reformatter 给每种语言定义格式化命令（在各语言文件里）。
;; 各语言再把自己的命令填进 my/format-function，\cf 统一调用它。
(use-package reformatter
  :ensure t
  :demand t)                        ; 各语言文件一加载就要用它的 reformatter-define

(defvar-local my/format-function nil
  "当前 buffer 按 \\cf 时调用的格式化函数，由各语言文件设置。")

(defun my/format-buffer ()
  "按当前语言格式化整个 buffer。"
  (interactive)
  (if my/format-function
      (funcall my/format-function)
    (user-error "这种文件还没有配置格式化（%s）" major-mode)))

(provide 'init-editing-utils)
;;; init-editing-utils.el ends here
