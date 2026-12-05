;;; init-treemacs.el --- 目录树 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package treemacs
  :ensure t
  :defer t
  :bind ("C-c e" . treemacs))                 ; C-c e 开关目录树（Evil 外也能用）

;; 直接用 treemacs 会显示工作区里记住的项目（之前记成了整个 ~，又大又慢）。
;; 改成每次只显示当前文件所在的项目；源码见 treemacs.el 的
;; treemacs-add-and-display-current-project-exclusively，它只会打开不会关，所以包一层开关。
(defun my/treemacs-toggle ()
  "开着就关；关着就只显示当前文件所在的项目（不在项目里就显示所在文件夹）。"
  (interactive)
  (require 'treemacs)
  (if (eq (treemacs-current-visibility) 'visible)
      (delete-window (treemacs-get-local-window))
    (treemacs-add-and-display-current-project-exclusively)))

(use-package treemacs-evil                    ; 在目录树里用 j/k 等 Vim 键
  :ensure t
  :after (treemacs evil))

(use-package treemacs-nerd-icons              ; 目录树图标用 nerd-icons，和状态栏统一
  :ensure t
  :after treemacs
  :config
  (treemacs-load-theme "nerd-icons"))

(provide 'init-treemacs)
;;; init-treemacs.el ends here
