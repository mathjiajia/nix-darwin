; extends

; zref-clever reference keys are identifiers, not prose.
((generic_command
  command: (command_name) @_command
  arg: (curly_group) @nospell)
  (#any-of? @_command "\\zcref" "\\zcref*"))

; The parser puts optional arguments beside the generic command.
((text
  (generic_command
    command: (command_name) @_command) .)
  . "["
  . [(text) (curly_group) "," "="]* @nospell
  . "]"
  . (curly_group) @nospell
  (#any-of? @_command "\\zcref" "\\zcref*"))
