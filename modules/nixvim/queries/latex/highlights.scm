; extends

((generic_command
   command: (command_name) @_cmd
   arg: (curly_group) @nospell)
 (#any-of? @_cmd "\\zcref" "\\zcref*"))

([
   (generic_command command: (command_name) @_cmd)
   (text (generic_command command: (command_name) @_cmd) .)
 ]
 . "["
 . [(text) (curly_group) "," "="]* @nospell
 . "]"
 . (curly_group) @nospell
 (#any-of? @_cmd "\\zcref" "\\zcref*"))
