;;; init-minibuffer.el --- 补全与搜索（对应 nvim 的 fzf-lua） -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package vertico                          ; 候选项竖着列出来，边打字边过滤
  :ensure t
  :config
  (vertico-mode 1))

(use-package orderless                        ; 模糊匹配：空格隔开几个词，顺序随意
  :ensure t
  :init
  (setq completion-styles '(orderless basic))
  (setq completion-category-overrides '((file (styles basic partial-completion)))))

(use-package marginalia                       ; 候选项右侧加说明：命令的文档、文件的大小
  :ensure t
  :config
  (marginalia-mode 1))

(use-package consult                          ; 带实时预览的搜索命令（consult-buffer 等）
  :ensure t
  :defer t)

;; 原生键位 + consult 增强：按键和 Emacs 教程一致，界面换成带预览的版本
(global-set-key [remap switch-to-buffer] #'consult-buffer) ; C-x b：切 buffer
(global-set-key (kbd "C-x C-r") #'consult-recent-file)      ; 最近打开的文件
(global-set-key (kbd "M-s r") #'consult-ripgrep)            ; 全项目搜文字
(global-set-key [remap imenu] #'consult-imenu)              ; M-g i：当前文件的标题、函数列表

(provide 'init-minibuffer)
;;; init-minibuffer.el ends here
