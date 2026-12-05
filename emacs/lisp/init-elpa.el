;;; init-elpa.el --- 包管理：从哪里下载插件 -*- lexical-binding: t -*-
;;; Commentary:
;;; Code:

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)

(provide 'init-elpa)
;;; init-elpa.el ends here
