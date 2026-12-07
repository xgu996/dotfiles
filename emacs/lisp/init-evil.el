;;; init-evil.el --- Vim 编辑方式与 leader 键（沿用 nvim 配置里的习惯） -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(use-package evil
  :ensure t
  :init
  (setq evil-want-keybinding nil)             ; 各种页面的 Vim 键位交给 evil-collection（必须在 Evil 加载前设）
  (setq evil-undo-system 'undo-redo)          ; 让 C-r 能重做
  :config
  (evil-mode 1)
  ;; H J K L 移动 5 格，W B 跳 5 个词（nvim keymaps.lua 第 15–20 行）
  (evil-define-key '(normal visual) 'global
    "H" (kbd "5h")
    "J" (kbd "5j")
    "K" (kbd "5k")
    "L" (kbd "5l")
    "W" (kbd "5w")
    "B" (kbd "5b"))
  ;; Shift+方向键切换窗口（nvim keymaps.lua 第 33–36 行）
  (evil-define-key '(normal visual motion) 'global
    (kbd "S-<left>")  #'windmove-left
    (kbd "S-<right>") #'windmove-right
    (kbd "S-<up>")    #'windmove-up
    (kbd "S-<down>")  #'windmove-down)
  ;; :q 和 nvim 一样关“窗口”：有分屏时只关当前窗口；只剩一个窗口时关掉当前文件，
  ;; 不退出 Emacs（退出用 Cmd+Q）。:wq 先保存再这样处理。
  (evil-ex-define-cmd "q" #'my/evil-quit)
  (evil-ex-define-cmd "wq" (lambda ()
                             (interactive)
                             (save-buffer)
                             (my/evil-quit))))

(defun my/evil-quit ()
  "有分屏就关当前窗口，否则关当前 buffer。目录树这类侧边窗口不算分屏。"
  (interactive)
  (if (cdr (seq-remove (lambda (w) (window-parameter w 'window-side))
                       (window-list nil 'no-minibuf)))
      (delete-window)
    (kill-current-buffer)))

;; 把 Dired、帮助页、插件列表等上百种页面统一调成 Vim 键位
(use-package evil-collection
  :ensure t
  :after evil
  :init
  ;; 不让 evil-collection 占用 K：它默认在 eglot 等十几种页面把 K 绑成“查文档”（eldoc），
  ;; 会盖掉上面 K = 5k 的设置（nvim 里 K 也一律是 5k）
  (setq evil-collection-key-blacklist '("K"))
  :config
  ;; Dired 里 evil-collection 占了 J（跳到文件）、H（硬链接）、L（加载 elisp）、B（字节编译），
  ;; 盖掉上面的 5 格移动；它设完 Dired 的键位后再改回来。只动 Dired，其他模式不变。
  (add-hook 'evil-collection-setup-hook
            (lambda (mode &rest _)
              (when (eq mode 'dired)
                (evil-define-key 'normal dired-mode-map
                  "J" (kbd "5j")
                  "H" (kbd "5h")
                  "L" (kbd "5l")
                  "B" (kbd "5b")))))
  (evil-collection-init))

;; ---- leader 键（沿用 nvim：\ 是 leader，Space 是 localleader）----
(evil-set-leader '(normal visual) (kbd "\\"))
(evil-set-leader '(normal visual) (kbd "SPC") t)   ; 最后的 t 表示这是 localleader

(defun my/find-file-in-project ()
  "在当前项目里找文件；不在项目里就退回普通的找文件。"
  (interactive)
  (if (project-current)
      (project-find-file)
    (call-interactively #'find-file)))

(evil-define-key 'normal 'global
  ;; 搜索类（nvim fzf-lua.lua 第 83–116 行）
  (kbd "<leader>fc")       #'execute-extended-command ; 搜命令，等于 M-x
  (kbd "<leader>ff")       #'my/find-file-in-project  ; 找文件（项目根）
  (kbd "<leader><leader>") #'my/find-file-in-project
  (kbd "<leader>fF")       #'find-file                ; 找文件（当前目录）
  (kbd "<leader>fr")       #'consult-recent-file      ; 最近打开的文件（带预览）
  (kbd "<leader>fb")       #'consult-buffer           ; 切 buffer（带预览）
  (kbd "<leader>,")        #'consult-buffer
  (kbd "<leader>fg")       #'consult-ripgrep          ; 全项目搜文字（ripgrep，实时）
  (kbd "<leader>/")        #'consult-ripgrep
  (kbd "<leader>fs")       #'consult-imenu            ; 当前文件的标题、函数列表
  (kbd "<leader>fk")       #'describe-bindings        ; 查看所有键位，等于 C-h b
  (kbd "<leader>f?")       #'describe-symbol          ; 查帮助，等于 C-h o
  ;; 文件与 buffer（nvim keymaps.lua 第 60–74 行）
  (kbd "<leader>e")  #'my/treemacs-toggle         ; 开关目录树（只显示当前项目，定义在 init-treemacs.el）
  (kbd "C-e")        #'my/treemacs-toggle         ; 同上（nvim 里也是 C-e）
  (kbd "<leader>bb") #'mode-line-other-buffer     ; 切回上一个 buffer
  (kbd "<leader>bd") #'kill-current-buffer        ; 关闭当前 buffer
  (kbd "<leader>bo") #'my/centaur-tabs-kill-others ; 关掉这一排的其他标签，定义在 init-tabs.el
  (kbd "<leader>bh") #'my/centaur-tabs-kill-left   ; 关掉左边的标签
  (kbd "<leader>bl") #'my/centaur-tabs-kill-right  ; 关掉右边的标签
  (kbd "[b")         #'centaur-tabs-backward      ; 上一个标签
  (kbd "]b")         #'centaur-tabs-forward       ; 下一个标签
  (kbd "<leader>qq") #'save-buffers-kill-terminal ; 退出 Emacs
  ;; 代码（nvim conform.lua 的 \cf）：格式化、代码操作、重命名
  (kbd "<leader>cf") #'my/format-buffer           ; 按当前语言格式化，定义在 init-editing-utils.el
  (kbd "<leader>ca") #'eglot-code-actions         ; 自动修复等代码操作
  (kbd "<leader>cr") #'eglot-rename               ; 重命名变量、函数
  ;; 分屏（nvim keymaps.lua 第 51–54 行）：sr/sb 光标跟到新窗口，sl/su 留在原处
  ;; s 原本绑着 evil-substitute，要先解开，才能把它当成 sr、sl 等的前缀
  "s" nil
  (kbd "sr") (lambda () (interactive) (select-window (split-window-right)))
  (kbd "sl") #'split-window-right
  (kbd "su") #'split-window-below
  (kbd "sb") (lambda () (interactive) (select-window (split-window-below)))
  ;; 保存（nvim keymaps.lua 第 95 行）
  (kbd "C-s") #'save-buffer)

(provide 'init-evil)
;;; init-evil.el ends here
