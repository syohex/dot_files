(setopt confirm-kill-processes nil
        custom-file "~/.emacs.d/custom.el"
        dabbrev-case-fold-search nil
        electric-indent-mode nil
        find-file-visit-truename t
        inhibit-startup-screen t
        large-file-warning-threshold (* 25 1024 1024)
        ls-lisp-dirs-first t
        parens-require-spaces nil
        read-file-name-completion-ignore-case t
        scroll-preserve-screen-position t
        split-width-threshold 160
        use-short-answers t
        view-read-only t
        dired-auto-revert-buffer t
        dired-dwim-target t
        dired-recursive-copies 'always
        dired-recursive-deletes 'always
        tab-bar-new-button-show nil
        tab-bar-close-button-show 'selected
        tab-bar-new-tab-choice "*scratch*"
        imenu-auto-rescan t
        visible-bell t
        eshell-banner-message "")

(setq-default indent-tabs-mode nil
              echo-keystrokes 0
              edebug-inhibit-emacs-lisp-mode-bindings t)

;; not create backup file
(setq backup-inhibited t
      delete-auto-save-files t)

(fido-vertical-mode +1)
(show-paren-mode +1)
(which-function-mode +1)
(tool-bar-mode -1)
(menu-bar-mode -1)
(save-place-mode +1)

(electric-pair-mode +1)

(tab-bar-mode +1)

(set-frame-font "HackGen Console 12" nil t)
(set-fontset-font t 'emoji "Segoe UI Symbol" nil 'prepend)
(set-fontset-font t 'symbol "Segoe UI Symbol" nil 'prepend)

(set-language-environment "Japanese")
(prefer-coding-system 'utf-8-unix)

(require 'package)
(add-to-list 'package-archives '("melpa" . "https://melpa.org/packages/") t)
(package-initialize)
(require 'use-package)

(setopt use-package-always-ensure t)

(use-package hippie-exp
  :config
  (setopt hippie-expand-try-functions-list
          '(try-expand-dabbrev
            try-complete-file-name
            try-complete-file-name-partially
            try-expand-dabbrev-all-buffers)
          hippie-expand-verbose nil))

(with-eval-after-load 'dired
  ;; Not create new buffer, if you chenge directory in dired
  (put 'dired-find-alternate-file 'disabled nil)
  (keymap-set dired-mode-map "RET" 'dired-find-alternate-file)
  (keymap-set dired-mode-map "r" 'wdired-change-to-wdired-mode)
  (keymap-set dired-mode-map "C-M-u" 'dired-up-directory))

(use-package vc
  :config
  (setopt vc-follow-symlinks t
          vc-handled-backends '(Git)))

(use-package paren
  :config
  (setopt show-paren-delay 0
          show-paren-style 'expression))

(use-package recentf
  :config
  (setopt recentf-exclude '(".recentf" "/elpa/" "CMakeCache.txt" "/share/emacs/" "/.git/"
                            "\\.mime-example" "\\.ido.last" "/tmp/" "/\\.cpanm/" "/Mail/" "\\.newsrc.*"
                            "/share/")
          recentf-max-saved-items 1000)
  (recentf-mode +1))

(use-package anzu2
  :vc (:url "https://github.com/syohex/emacs-anzu2.git" :rev :newest)
  :config
  (global-anzu2-mode +1)
  :bind
  (("M-%" . anzu2-query-replace-regexp)
   ("ESC M-%" . anzu2-query-replace-at-cursor)
   ("C-x %" . anzu2-replace-at-cursor-thing)))

(use-package editutil
  :vc (:url "https://github.com/syohex/emacs-editutil.git" :rev :newest)
  :config
  (editutil-default-setup))

(use-package syohex-theme
  :vc (:url "https://github.com/syohex/emacs-syohex-theme.git" :rev :newest)
  :config
  (load-theme 'syohex t))

(use-package markdown-mode
  :defer t
  :init
  (add-to-list 'auto-mode-alist '("\\.md\\'" . gfm-mode))
  :config
  (setq-default markdown-gfm-use-electric-backquote nil
                markdown-indent-on-enter nil
                markdown-make-gfm-checkboxes-buttons nil))

(use-package company
  :config
  (setopt company-backends
          '(company-capf company-files company-dabbrev-code company-keywords company-dabbrev))
  (global-company-mode +1)
  (add-hook 'eshell-mode-hook (lambda () (company-mode -1)))

  :bind
  (("C-M-i" . company-complete)
   :map company-active-map
   ("C-n" . company-select-next)
   ("C-p" . company-select-previous)
   ("C-s" . company-filter-candidates)
   ("C-i" . company-complete-selection)
   :map lisp-interaction-mode-map
   ("C-M-i" . company-complete)
   :map emacs-lisp-mode-map
   ("C-M-i" . company-complete)))

(defun my/c-mode-hook ()
  (c-set-style "k&r")
  (c-toggle-electric-state -1)
  (setq c-basic-offset 4)
  (setq-local comment-start "//" comment-end ""))

(add-hook 'c-mode-hook 'my/c-mode-hook)
(add-hook 'c++-mode-hook 'my/c-mode-hook)

(with-eval-after-load 'cc-mode
  (advice-add 'c-update-modeline :around #'ignore)

  (keymap-set c-mode-map "M-q" nil)
  (keymap-set c-mode-map "C-c o" #'ff-find-other-file)
  (keymap-set c++-mode-map "C-c o" #'ff-find-other-file))

(use-package ghostel
  :config
  (setopt ghostel-shell "pwsh")
  (keymap-set project-prefix-map "t" #'ghostel-project-new))

(defconst my/csharp--ident "[A-Za-z_][A-Za-z0-9_]*")

(defconst my/csharp--mods
  (concat "\\(?:\\(?:public\\|private\\|protected\\|internal\\|static\\|sealed\\|"
          "abstract\\|partial\\|readonly\\|virtual\\|override\\|async\\|unsafe\\|"
          "extern\\|new\\|file\\|required\\|const\\|volatile\\)[ \t]+\\)")
  "modifiers")

(defconst my/csharp--access
  "\\(?:public\\|private\\|protected\\|internal\\)"
  "access modifiers")

(defconst my/csharp--type
  (concat "[A-Za-z_][A-Za-z0-9_.]*"      ; 型名 / 名前空間付き
          "\\(?:<[^()=;]+>\\)?"          ; ジェネリクス (ネスト可)
          "[?]?"                         ; nullable
          "\\(?:\\[[], ]*\\]\\)*")       ; 配列
  "type")

(defconst my/csharp-imenu-generic-expression
  `(("Namespaces"
     ,(concat "^[ \t]*namespace[ \t]+\\([A-Za-z_][A-Za-z0-9_.]*\\)") 1)

    ("Classes"
     ,(concat "^[ \t]*" my/csharp--mods "*"
              "\\(?:class\\|record\\(?:[ \t]+class\\)?\\)[ \t]+\\("
              my/csharp--ident "\\)") 1)

    ("Structs"
     ,(concat "^[ \t]*" my/csharp--mods "*"
              "\\(?:record[ \t]+\\)?struct[ \t]+\\(" my/csharp--ident "\\)") 1)

    ("Interfaces"
     ,(concat "^[ \t]*" my/csharp--mods "*"
              "interface[ \t]+\\(" my/csharp--ident "\\)") 1)

    ("Enums"
     ,(concat "^[ \t]*" my/csharp--mods "*"
              "enum[ \t]+\\(" my/csharp--ident "\\)") 1)

    ("Delegates"
     ,(concat "^[ \t]*" my/csharp--mods "*"
              "delegate[ \t]+" my/csharp--type "[ \t]+\\("
              my/csharp--ident "\\)") 1)

    ("Constructors"
     ,(concat "^[ \t]*" my/csharp--mods "+"
              "\\(" my/csharp--ident "\\)[ \t]*(") 1)

    ("Methods"
     ,(concat "^[ \t]*" my/csharp--mods "+"
              my/csharp--type "[ \t]+\\(" my/csharp--ident "\\)"
              "\\(?:<[^>()]*>\\)?[ \t]*(") 1)

    ("Properties"
     ,(concat "^[ \t]*" my/csharp--mods "+"
              my/csharp--type "[ \t]+\\(" my/csharp--ident "\\)"
              "[ \t]*\\(?:{\\|=>\\|$\\)") 1)

    ("Fields"
     ,(concat "^[ \t]*" my/csharp--mods "+"
              my/csharp--type "[ \t]+\\(" my/csharp--ident "\\)"
              "[ \t]*\\(?:;\\|=[^=>]\\)") 1)))

(defun my/csharp-setup-imenu ()
  (setq-local imenu-generic-expression my/csharp-imenu-generic-expression)
  (setq-local imenu-case-fold-search nil)
  (setq-local imenu-create-index-function #'imenu-default-create-index-function))

(add-hook 'csharp-mode-hook #'my/csharp-setup-imenu)
