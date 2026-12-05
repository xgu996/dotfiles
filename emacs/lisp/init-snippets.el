;;; init-snippets.el --- 代码片段（对应 nvim blink-cmp 的 snippets） -*- lexical-binding: t -*-
;;; Commentary:
;; yasnippet 负责展开片段，Tab / S-Tab 在片段的空位之间跳（和 nvim 一样）；
;; yasnippet-snippets 是现成的片段库（LaTeX、Python、C/C++、Emacs Lisp 都有）；
;; yasnippet-capf 让片段出现在 corfu 的补全列表里，接法见 init-corfu.el。
;;; Code:

(use-package yasnippet
  :ensure t
  :config
  (yas-global-mode 1))

(use-package yasnippet-snippets
  :ensure t
  :after yasnippet)

(use-package yasnippet-capf
  :ensure t
  :after (yasnippet cape))

(provide 'init-snippets)
;;; init-snippets.el ends here
