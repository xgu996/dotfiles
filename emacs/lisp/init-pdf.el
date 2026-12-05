;;; init-pdf.el --- 在 Emacs 里看 PDF（pdf-tools） -*- lexical-binding: t -*-
;;; Commentary:
;; pdf-tools 用 poppler 渲染，放大不糊，能搜索、高亮、点链接；
;; 和 AUCTeX 配合做 SyncTeX 双向跳转（见 init-tex.el）。
;; 设置参照 Doom Emacs 的 modules/tools/pdf/config.el（doomemacs/modules 仓库），用的是
;; pdf-tools 稳定的单页模式。
;;
;; 2026-12-04 试过 pdf-tools 新加的连续滚动（pdf-view-roll-minor-mode），问题接连出现：
;; 拖滚动条被拉回、+/- 缩放把页面缩到发黑、PgUp/PgDn 改变大小。每修一处又冒出一处，
;; Doom 也不用它，所以撤掉，回到单页模式。
;;
;; 键位（evil-collection 提供，加上下面几个）：
;;   j/k 滚动  J/K 或 PgDn/PgUp 翻页  gg/G 首页/末页  + - 缩放  空格/Shift+空格 往下/往上
;;   o 目录    d 双页 ↔ 单页
;;; Code:

;; 编译 epdfinfo 时固定用 Homebrew 的 pkg-config（pdf-tools README：别的 pkg-config 会导致找不到 poppler）
(when (file-executable-p "/opt/homebrew/bin/pkg-config")
  (setenv "PKG_CONFIG" "/opt/homebrew/bin/pkg-config"))

(use-package pdf-tools
  :ensure t
  :defer t                                   ; 打开 PDF 时才加载（由下面的 pdf-loader-install 安排）
  :init
  ;; 打开 PDF 时才加载；epdfinfo 没编译过就直接编译，不弹窗询问
  (pdf-loader-install :no-query)
  :config
  (setq-default pdf-view-display-size 'fit-width)  ; 铺满窗口宽度（Doom 用 fit-page 整页；分屏写论文时宽度更合适）
  ;; Retina 屏用高分辨率渲染，字更清楚（Doom 的设置，代价是多占内存）
  (setq pdf-view-use-scaling t
        pdf-view-use-imagemagick nil)
  ;; 默认白底原色。想临时换深色：M-x pdf-view-midnight-minor-mode（颜色用 catppuccin mocha）
  (setq pdf-view-midnight-colors '("#cdd6f4" . "#1e1e2e"))
  ;; Evil 的光标会让 PDF 页面闪烁，在 PDF 里不画光标（Doom 的修复，见 doomemacs/core#1107）
  (add-hook 'pdf-view-mode-hook
            (lambda () (setq-local evil-normal-state-cursor (list nil))))

  (evil-define-key 'normal pdf-view-mode-map
    ;; d：双页（左右两个窗口像翻开的书）↔ 单页（d = double；PDF 里没有可删的东西）
    "d" #'my/pdf-two-page-toggle
    ;; 空格往下、Shift+空格往上（pdf-tools 原本的键）。全局把空格设成了 localleader，
    ;; 在 PDF 里会把它吃掉，这里还原。
    (kbd "SPC")   #'pdf-view-scroll-up-or-next-page
    (kbd "S-SPC") #'pdf-view-scroll-down-or-previous-page))

;; 记住每个 PDF 上次看到的页和缩放，重新打开回到那里（Doom 也用它；
;; 靠 save-place-mode 保存，它在 init-editing-utils.el 里打开）
(use-package saveplace-pdf-view
  :ensure t
  :after pdf-view)

;; 大 PDF 不再问“文件很大，真的要打开吗”（Doom 的设置）
(defun my/pdf-no-large-file-prompt (fn size op-type filename &optional offer-raw)
  (unless (string-match-p "\\.pdf\\'" filename)
    (funcall fn size op-type filename offer-raw)))
(advice-add 'abort-if-file-too-large :around #'my/pdf-no-large-file-prompt)

;; 双页：pdf-tools 自己没有。同一个 PDF 开在左右两个窗口，一边翻页另一边跟着翻：
;; 左边总是页码小的，右边是下一页。
;; 起初用 GNU ELPA 的 doc-view-follow，但它借 follow.el 的排序（先比上下、再比左右）
;; 判断窗口先后，实际出现了左右颠倒（左大右小），所以改成自己按水平位置判断。
(defvar-local my/pdf-two-page nil "当前 PDF 是否在双页状态。")
(defvar my/pdf-two-page--syncing nil "正在同步时为 t，避免另一边翻页又反过来触发同步。")

(defun my/pdf-two-page--windows ()
  "显示当前 PDF 的窗口，按从左到右排序。"
  (sort (get-buffer-window-list nil 'no-minibuf)
        (lambda (a b) (< (window-left-column a) (window-left-column b)))))

(defun my/pdf-two-page--sync (&rest _)
  "当前窗口翻页后，让另一个窗口显示相邻的页：左边页码小，右边页码大。"
  (when (and my/pdf-two-page (not my/pdf-two-page--syncing))
    (let* ((my/pdf-two-page--syncing t)
           (wins (my/pdf-two-page--windows))
           (idx (seq-position wins (selected-window)))
           (last (pdf-cache-number-of-pages)))
      (when (and idx (= (length wins) 2))
        ;; 左边窗口应显示的页：右边在第 1 页时右边挪到第 2 页；左边到了最后一页时退一页，
        ;; 保证两边总是相邻的两页
        (let ((left (max 1 (min (- (pdf-view-current-page) idx) (1- last)))))
          (cl-loop for w in wins
                   for p from left
                   do (with-selected-window w
                        (unless (= (pdf-view-current-page) (min p last))
                          (pdf-view-goto-page (min p last))))))))))

(defun my/pdf-two-page-toggle ()
  "在双页（左右并排、同步翻页）和单页之间切换。"
  (interactive)
  (if my/pdf-two-page
      (progn
        (setq my/pdf-two-page nil)
        (remove-hook 'pdf-view-after-change-page-hook #'my/pdf-two-page--sync t)
        (dolist (w (get-buffer-window-list nil nil))
          (unless (eq w (selected-window)) (delete-window w)))
        (pdf-view-fit-width-to-window))
    (split-window-right)                  ; 当前窗口在左，新窗口在右
    (dolist (w (get-buffer-window-list nil nil))
      (with-selected-window w (pdf-view-fit-page-to-window)))
    (setq my/pdf-two-page t)
    (add-hook 'pdf-view-after-change-page-hook #'my/pdf-two-page--sync nil t)
    (my/pdf-two-page--sync)))

(provide 'init-pdf)
;;; init-pdf.el ends here
