; extends

((generic_command
   command: (command_name) @_cmd
   arg: (curly_group) @nospell)
 (#any-of? @_cmd "\\zcref" "\\zcref*"))

; The parser may wrap the command in (text) before the optional argument.
([
   (generic_command command: (command_name) @_cmd)
   (text (generic_command command: (command_name) @_cmd) .)
 ]
 . "["
 . [(text) (curly_group) "," "="]* @nospell
 . "]"
 . (curly_group) @nospell
 (#any-of? @_cmd "\\zcref" "\\zcref*"))
