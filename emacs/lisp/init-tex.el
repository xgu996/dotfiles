;;; init-tex.el --- LaTeX：AUCTeX（对应 nvim 的 vimtex）+ texlab + tex-fmt-merge -*- lexical-binding: t -*-
;;; Commentary:
;; Purcell 没有 LaTeX 配置，键位照 nvim 的 lua/plugins/vimtex.lua（localleader = 空格）。
;; AUCTeX 装好后，.tex 文件用 LaTeX-mode（不再是 Emacs 自带的 latex-mode）。
;; 自带 latex-mode 的公式上色按块配对 $，块从行内公式中间开始时会配错，把行间公式也涂绿；
;; AUCTeX 的 font-latex 没有这个问题，而且行内、行间公式同一种颜色。
;;
;; SPC l l  编译（latexmk）        SPC l v  在右侧分屏看 PDF，并跳到光标处（正向跳转）
;; SPC l e  错误列表               SPC l k  停止编译
;; SPC l c  清理辅助文件           SPC l C  清理（含 PDF）
;; SPC l t  目录（RefTeX）         SPC e e  插入环境（从列表选）   SPC e c  改当前环境名
;; PDF 上按住 Ctrl 点一下：跳回源码对应行（反向跳转）
;; evil-tex：文本对象 ie/ae（环境）、im/am（公式）、ic/ac（命令）、id/ad（定界符），
;;           ts 开头切换：tse 环境加减 *，tsm 行内↔行间公式，tsd \left\right，tsc 命令加减 *
;; CDLaTeX：数学里 `a → \alpha 等速写；fr Tab → \frac{}{} 等模板
;;; Code:

(use-package auctex
  :ensure t
  :defer t
  :init
  (setq TeX-auto-save t          ; 解析过的宏包信息存下来，下次打开更快
        TeX-parse-self t         ; 打开时解析文档，\ref、\cite、宏包命令才能补全
        TeX-save-query nil)      ; 编译前自动保存，不问
  (setq-default TeX-master nil)  ; 多文件论文：第一次打开子文件时问主文件是哪个
  ;; SyncTeX：编译时生成位置对照表，PDF 和源码才能互相跳
  (setq TeX-source-correlate-mode t
        TeX-source-correlate-start-server t)
  ;; 看 PDF 用 pdf-tools（Emacs 里分屏），不用 Skim
  (setq TeX-view-program-selection '((output-pdf "PDF Tools")))
  ;; 编译完成后，已经打开的 PDF 自动重新加载
  (add-hook 'TeX-after-compilation-finished-functions #'TeX-revert-document-buffer))

(defun my/latex-compile ()
  "用 latexmk 编译主文件，不询问（对应 vimtex 的 \\ll）。"
  (interactive)
  (TeX-command "LaTeXMk" #'TeX-master-file -1))

(defun my/latex-clean-all ()
  "清理辅助文件和 PDF（对应 vimtex 的 \\lC）。"
  (interactive)
  (TeX-clean t))

(with-eval-after-load 'latex
  (evil-define-key 'normal LaTeX-mode-map
    (kbd "<localleader>ll") #'my/latex-compile
    (kbd "<localleader>lv") #'TeX-view
    (kbd "<localleader>le") #'TeX-error-overview
    (kbd "<localleader>lk") #'TeX-kill-job
    (kbd "<localleader>lc") #'TeX-clean
    (kbd "<localleader>lC") #'my/latex-clean-all
    (kbd "<localleader>lt") #'reftex-toc
    (kbd "<localleader>ee") #'LaTeX-environment
    (kbd "<localleader>ec") (lambda () (interactive) (LaTeX-environment t))))

;; RefTeX（Emacs 自带）：\ref、\cite、\label 的选择列表和目录
(setq reftex-plug-into-AUCTeX t)
(add-hook 'LaTeX-mode-hook #'turn-on-reftex)

;; CDLaTeX：数学速写和模板
(use-package cdlatex
  :ensure t
  :hook (LaTeX-mode . turn-on-cdlatex))

;; evil-tex：vimtex 风格的文本对象和切换
(use-package evil-tex
  :ensure t
  :init
  (setq evil-tex-toggle-override-t t   ; ts 开头做切换（和 vimtex 一样）
        evil-tex-toggle-override-m nil) ; m 保持 Vim 原来的“设标记”
  :hook (LaTeX-mode . evil-tex-mode))

;; ---- LSP：texlab ----
(with-eval-after-load 'eglot
  (add-to-list 'eglot-server-programs
               '((LaTeX-mode latex-mode plain-tex-mode bibtex-mode) "texlab")))

(add-hook 'LaTeX-mode-hook #'my/eglot-ensure-in-project)

;; ---- 格式化：\cf ----
;; ~/dotfiles/tex-fmt/tex-fmt-merge（和 nvim 的 conform 共用同一个脚本）
;;   1. 合并段落里的短行；公式里只保留 \\ 处的换行
;;   2. tex-fmt 按 ~/dotfiles/tex-fmt/tex-fmt.toml 折行、缩进、对齐表格
;;   3. 对齐 align、aligned、矩阵、cases 里的 &；超长公式在 + - = 前断开
;; 出错时脚本返回非 0，reformatter 不会改动 buffer。
(reformatter-define tex-fmt-merge
  :program "python3"
  :args (list "-I" (expand-file-name "~/dotfiles/tex-fmt/tex-fmt-merge")))

(add-hook 'LaTeX-mode-hook
          (lambda () (setq my/format-function #'tex-fmt-merge-buffer)))

;; 路径补全（cape-file）：Emacs 默认把 { } $ 当成文件名的一部分，
;; \includegraphics{figs/fl 会被看成文件 "includegraphics{figs/fl"，补不出来。
;; LaTeX 里花括号和 $ 不会出现在文件名中，去掉它们（默认值 "-@~/[:alnum:]_.${}#%,:"）。
(add-hook 'LaTeX-mode-hook
          (lambda () (setq-local thing-at-point-file-name-chars "-@~/[:alnum:]_.#%,:")))

(add-hook 'LaTeX-mode-hook #'visual-line-mode)  ; 长行在单词之间折行显示

(provide 'init-tex)
;;; init-tex.el ends here
