;;; init-themes.el --- 字体与主题 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

;; 字体：英文 Iosevka 等宽细体 16pt（和状态栏同一家族），中文用苹方
;; 字重可选 thin / extra-light / light（越往前越细）
(set-face-attribute 'default nil :family "Iosevka Nerd Font Mono" :weight 'light :height 160)
(set-fontset-font t 'han (font-spec :family "PingFang SC"))      ; 汉字
(set-fontset-font t 'cjk-misc (font-spec :family "PingFang SC")) ; 中文标点

;; 换主题前先卸下旧主题，避免颜色叠加
(advice-add 'load-theme :before
            (lambda (&rest _) (mapc #'disable-theme custom-enabled-themes)))

;; ---- 补上 catppuccin 没管到的颜色（定义在前，下面加载主题后调用）----
;; 2026-12-04 扫描：主题没设、插件用自带颜色（不在 catppuccin 调色板里）的 face 有 96 个，
;; 这里补平常看得见的那些：目录树图标、LaTeX、标签栏、分屏线、跳转闪烁、特殊字符等。
;; Customize 界面、包列表、测试报告等不常见的没补。
;; 颜色用 catppuccin-color 按名字取，换 flavor（如浅色 latte）会跟着变。
(defun my/catppuccin-fill-gaps ()
  "用当前 catppuccin 调色板，给主题没覆盖的 face 上色。"
  (let ((c (lambda (name) (catppuccin-color name))))
    ;; 目录树等处的图标（nerd-icons）：red/lred/dred… 按色名映射到调色板
    (dolist (m '(("red" red maroon red red) ("green" green green teal nil)
                 ("yellow" yellow yellow peach nil) ("blue" blue sky sapphire sapphire)
                 ("maroon" maroon flamingo maroon nil) ("purple" mauve lavender mauve lavender)
                 ("orange" peach peach peach nil) ("cyan" teal sky teal sky)
                 ("pink" pink flamingo pink nil) ("silver" overlay2 subtext0 overlay1 nil)))
      (pcase-let ((`(,name ,base ,light ,dark ,alt) m))
        (custom-theme-set-faces
         'user
         `(,(intern (format "nerd-icons-%s" name)) ((t :foreground ,(funcall c base))))
         `(,(intern (format "nerd-icons-l%s" name)) ((t :foreground ,(funcall c light))))
         `(,(intern (format "nerd-icons-d%s" name)) ((t :foreground ,(funcall c dark)))))
        (when alt
          (custom-theme-set-faces
           'user `(,(intern (format "nerd-icons-%s-alt" name)) ((t :foreground ,(funcall c alt))))))))
    (custom-theme-set-faces
     'user
     ;; LaTeX（AUCTeX）：公式用蓝色，和 nvim 的 catppuccin 一致（treesitter.lua 的 @markup.math = blue）
     `(font-latex-math-face ((t :foreground ,(funcall c 'blue))))
     `(font-latex-script-char-face ((t :foreground ,(funcall c 'sky))))      ; ^ _
     `(font-latex-verbatim-face ((t :foreground ,(funcall c 'teal))))
     `(font-latex-sedate-face ((t :foreground ,(funcall c 'overlay2))))     ; \usepackage 等次要命令
     `(font-latex-underline-face ((t :foreground ,(funcall c 'yellow))))
     `(font-latex-sectioning-5-face ((t :foreground ,(funcall c 'yellow) :weight bold)))
     `(font-latex-doctex-documentation-face ((t :background ,(funcall c 'surface0))))
     `(TeX-error-description-tex-said ((t :foreground ,(funcall c 'sky))))
     `(TeX-error-description-warning ((t :foreground ,(funcall c 'peach))))
     `(TeX-error-description-error ((t :foreground ,(funcall c 'red))))
     ;; 标签栏：当前标签下面那条线、暗掉的标签
     `(centaur-tabs-active-bar-face ((t :background ,(funcall c 'mauve))))
     `(centaur-tabs-dim-buffer-face ((t :foreground ,(funcall c 'overlay0))))
     ;; 分屏之间的线、状态栏留白
     `(window-divider-first-pixel ((t :foreground ,(funcall c 'surface0))))
     `(window-divider-last-pixel ((t :foreground ,(funcall c 'surface0))))
     `(spacious-padding-line-active ((t :foreground ,(funcall c 'lavender))))
     `(spacious-padding-line-inactive ((t :foreground ,(funcall c 'surface1))))
     `(separator-line ((t :background ,(funcall c 'surface1))))
     ;; gd 等跳转后的一闪
     `(pulse-highlight-start-face ((t :background ,(funcall c 'surface2))))
     `(pulse-highlight-face ((t :background ,(funcall c 'surface2))))
     ;; 搜索分组、第二选区、书签
     `(isearch-group-1 ((t :foreground ,(funcall c 'base) :background ,(funcall c 'pink))))
     `(isearch-group-2 ((t :foreground ,(funcall c 'base) :background ,(funcall c 'maroon))))
     `(secondary-selection ((t :background ,(funcall c 'surface1))))
     `(bookmark-face ((t :foreground ,(funcall c 'peach))))
     ;; 特殊字符（不换行空格、转义字符等）
     `(escape-glyph ((t :foreground ,(funcall c 'peach))))
     `(homoglyph ((t :foreground ,(funcall c 'peach))))
     `(nobreak-hyphen ((t :foreground ,(funcall c 'peach))))
     ;; 行号刻度、Evil 提示、Emacs Lisp 里的几处
     `(line-number-minor-tick ((t :background ,(funcall c 'surface1))))
     `(line-number-major-tick ((t :background ,(funcall c 'surface2))))
     `(evil-ex-info ((t :foreground ,(funcall c 'red))))
     `(minibuffer-nonselected ((t :foreground ,(funcall c 'base) :background ,(funcall c 'yellow))))
     `(elisp-shorthand-font-lock-face ((t :foreground ,(funcall c 'teal))))
     `(elisp-rx ((t :foreground ,(funcall c 'blue))))
     `(elisp-major-mode-name ((t :foreground ,(funcall c 'green))))
     `(elisp-condition ((t :foreground ,(funcall c 'red))))
     `(elisp-symbol-at-mouse ((t :background ,(funcall c 'surface1)))))))

(use-package catppuccin-theme
  :ensure t                         ; 没装就自动从仓库下载
  :config
  (setq catppuccin-flavor 'mocha)   ; latte(浅) / frappe / macchiato / mocha(深)
  (load-theme 'catppuccin t)
  (my/catppuccin-fill-gaps))        ; 补上主题没覆盖的颜色（见上）

;; 彩虹括号：括号按嵌套层数上色，颜色由 catppuccin 主题自带（红→桃→黄→绿→蓝→薰衣草→紫→栗）
(use-package rainbow-delimiters
  :ensure t
  :hook ((prog-mode . rainbow-delimiters-mode)     ; 所有编程语言：Emacs Lisp、Python、C/C++…
         (LaTeX-mode . rainbow-delimiters-mode)))  ; LaTeX 的花括号嵌套也很深

(provide 'init-themes)
;;; init-themes.el ends here
