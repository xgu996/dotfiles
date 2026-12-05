;;; init-misc.el --- 其他文件类型的识别 -*- lexical-binding: t -*-
;;; Commentary:
;; dotfiles 里的文件去掉了开头的点（zshrc 而不是 .zshrc），Emacs 认不出来，
;; 会用没有高亮的 fundamental-mode。这里补上。
;;; Code:

;; zsh：dotfiles 里的 zshrc、zprofile、zshenv 等 → sh-mode，并指定按 zsh 的语法高亮
(add-to-list 'auto-mode-alist '("/z\\(?:shrc\\|profile\\|shenv\\|login\\|logout\\)\\'" . sh-mode))
(add-hook 'sh-mode-hook
          (lambda ()
            (when (and buffer-file-name
                       (string-match-p "/z\\(?:shrc\\|profile\\|shenv\\|login\\|logout\\)\\'" buffer-file-name))
              (sh-set-shell "zsh" t t))))

;; 不用另配：tmux.conf 自带 conf-unix-mode；tmux/*.tmux 是 bash 脚本（第一行 #!/usr/bin/env bash），
;; Emacs 按第一行认成 sh-mode（bash）。

(provide 'init-misc)
;;; init-misc.el ends here
