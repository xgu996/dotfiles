; Doxygen 注释内部的高亮 —— 从 nvim-treesitter 的 runtime/queries 原样拷来
;
; 为什么要在这儿放一份: cpp/injections.scm 会把 /** */ 注释注入 doxygen 语言,
; 但 nvim-treesitter 的 runtime/queries 目录并不在 runtimepath 上 (本配置只拿它
; 管 parser, 没挂它的 runtime)。结果是注入把 doxygen 树建起来了, 却找不到查询去
; 上色 —— @file / @param / @brief 这些标签和正文一个颜色。
;
; 生效还需要 parser 本身:  :TSInstall doxygen
; 装完之后 site/queries/ 下也会有一份, 那份在 rtp 上更靠后会覆盖这里, 属正常。
;
; 相关: 这套配置里注释占屏幕七成 (见 plugins/colorscheme.lua 的可读性下限那段),
; 把标签从散文里挑出来是长文档块里唯一的路标。

((tag_name) @keyword
  (#set! priority 105))

[
  "@code"
  "@endcode"
] @keyword

(identifier) @variable

((tag
  (tag_name) @_param
  (identifier) @variable.parameter)
  (#any-of? @_param "@param" "\\param"))

(function
  (identifier) @function)

(function_link) @function

(emphasis) @markup.italic

[
  "\\a"
  "\\c"
] @tag

(code_block_language) @label

[
  "in"
  "out"
  "inout"
] @keyword.modifier

"~" @operator

[
  "<a"
  ">"
  "</a>"
] @tag

[
  "."
  ","
  "::"
  (code_block_start)
  (code_block_end)
] @punctuation.delimiter

[
  "("
  ")"
  "{"
  "}"
  "["
  "]"
] @punctuation.bracket

(code_block_content) @none
