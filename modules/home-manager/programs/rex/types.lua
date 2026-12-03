---@meta _

-- Editor definitions only; do not require this file from init.lua.
-- Lua API: https://www.superlogical.com/rex/docs/reference/lua
-- Custom UI: https://www.superlogical.com/rex/docs/customize/custom-ui
-- Resume rules: https://www.superlogical.com/rex/docs/customize/resume-rules
-- Checked against Rex 1.0.0-preview.2 (API 31).

---@class rex: rex.Server
---@field bind        fun(key: string, action: string | rex.KeyHandler, args?: table)                              Config only; named actions are bound at load time.
---@field unbind      fun(key: string | rex.Binding | { mode: string }, target?: string | rex.KeyHandler): integer Config only.
---@field mode        fun(name: string, options?: { exclusive?: boolean })                                         Config at load time.
---@field bindings    fun(filter?: { key?: string, mode?: string, action?: string }): rex.Binding[]                Config at load time.
---@field modes       fun(): rex.Mode[]                                                                            Config at load time.
---@field action      fun(action: rex.Action)                                                                      Define an action while loading a config or script.
---@field invoke      fun(name: string, args?: table): any, string?                                                Run an action; the second result is an error message. Calls nest up to 16 deep.
---@field client      rex.Client
---@field ui          rex.Ui                                                                                       Prompts in the command palette; needs API revision 17.
---@field layout      rex.LayoutBuilder
---@field host        fun(host: rex.Host)                                                                          Config at load time.
---@field set         fun(key: string, value: rex.SettingValue)                                                    Config at load time; an unknown key is a warning. Checked but ignored in scripts.
---@field match       rex.Match                                                                                    Argument matchers for resume rules.
---@field servers     fun(): string[]
---@field server      fun(label: string): rex.Server                                                               Remote calls need explicit session and block IDs. An unknown label raises an error.
---@field exec        rex.Exec
---@field json        rex.Json
---@field log         fun(level_or_message: rex.LogLevel | string, message?: string)                               With one argument, the level is info.
---@field on          rex.On                                                                                       Script only, at load time; not from inside a handler.
---@field wait        rex.Wait                                                                                     Script only; timeout is in seconds.
---@field sleep       fun(seconds: number)                                                                         Script only.
---@field stop        fun(code?: integer)                                                                          Script only; exits immediately, defaulting to status 0.
---@field after       fun(seconds: number, callback: fun(ctx: rex.Context)): rex.Timer                             Script only; runs once.
---@field every       fun(seconds: number, callback: fun(ctx: rex.Context)): rex.Timer                             Script only; repeats until cancelled.
---@field args        table<string, any>                                                                           Script only; absent in init.lua.
---@field session_id? string                                                                                       Script only.
---@field block_id?   string                                                                                       Script only; absent without a target block.

---@class rex.Server
---@field session rex.Session
---@field block   rex.Block
---@field call    fun(method: string, args?: table): table?, string? Any server method, such as session.transfer_window, which rex.session lacks. API failures return nil and an error message.

---@class rex.Client
---@field queue fun(name: string, args?: table) In a config action, runs after the action succeeds; immediate in scripts. Raises an error when no client can be asked.

-- Prompts work only inside an action's run function and functions it calls directly.
-- In key-bound functions, rex.on handlers, top-level config, pcall or xpcall,
-- rex.invoke, and library callbacks, both return nil and "failed" without asking.
-- Every connected Rex app that can show prompts is asked; the first answer wins.
---@class rex.Ui
---@field input fun(prompt: rex.ui.InputPrompt): string?, rex.ui.Reason?, string? Returns the submitted text exactly as typed, possibly empty.
---@field pick  rex.ui.Pick

-- Returns the chosen item's id. A malformed call, such as a missing title or
-- a duplicate id, raises an error instead of returning nil.
---@class rex.ui.Pick
---@overload fun(prompt: rex.ui.PickManyPrompt): string[]?, rex.ui.Reason?, string?
---@overload fun(prompt: rex.ui.PickOtherPrompt): (string | rex.ui.OtherAnswer)?, rex.ui.Reason?, string?
---@overload fun(prompt: rex.ui.PickPrompt): string?, rex.ui.Reason?, string?

-- The third result, detail, is set only for "failed"; its wording can change between versions.
---@alias rex.ui.Reason
--- | "cancelled" The person closed the prompt without answering.
--- | "timeout" Nobody answered within the timeout.
--- | "no_client" No Rex app was connected, or every app showing the prompt lost its connection.
--- | "unsupported" No connected app can show prompts.
--- | "busy" Every app that could show the prompt is already showing another one.
--- | "failed" Anything else, including a call from where prompts don't work.

---@class rex.ui.InputPrompt
---@field title        string Required; names the question.
---@field placeholder? string The hint shown while the field is empty.
---@field value?       string The text the field starts with.
---@field confirm?     string The submit row's label; defaults to Use "…" with the typed text.
---@field timeout?     number Seconds to wait for an answer; defaults to 300, at most 3600.

-- placeholder and value apply to the field that filters the list.
---@class rex.ui.PickOptions: rex.ui.InputPrompt
---@field items(rex.ui.Item | string)[] Up to 2,000 items in display order. A string supplies both the id and title.

---@class rex.ui.PickPrompt: rex.ui.PickOptions
---@field multiple?    false
---@field allow_other? false

-- Returns ids in the order of items; an empty list when nothing is ticked.
-- Cmd+Return confirms.
---@class rex.ui.PickManyPrompt: rex.ui.PickOptions
---@field multiple     true
---@field allow_other? false

-- Typed text comes back as { text = "..." }, so it can't be mistaken for an id.
---@class rex.ui.PickOtherPrompt: rex.ui.PickOptions
---@field allow_other true
---@field multiple?   false

---@class rex.ui.Item
---@field id        string      What rex.ui.pick returns; required and unique within items.
---@field title?    string      The main text; defaults to id.
---@field subtitle? string      A second, quieter line.
---@field icon?     rex.ui.Icon Other names are ignored with a warning.
---@field detail?   string      Short text at the far end of the row, such as a file's status.
---@field selected? boolean     Starts the item ticked; only with multiple.

---@class rex.ui.OtherAnswer
---@field text string

---@alias rex.ui.Icon "document" | "folder" | "branch" | "terminal" | "code" | "server" | "database" | "package" | "globe" | "link" | "person" | "tag" | "clock" | "star" | "gear" | "plus"

---@class rex.Context
---@field session_id? string
---@field block_id?   string
---@field client_id?  string
---@field origin?     rex.Origin
---@field server?     any        Server context, when supplied by Rex.

-- How an action was run; timer is for rex.after and rex.every callbacks.
---@alias rex.Origin "key" | "palette" | "cli" | "api" | "script" | "timer" | string

---@alias rex.KeyHandler fun(ctx: rex.Context, ev: rex.KeyEvent): boolean?

---@class rex.KeyEvent
---@field keybinding string   The last key of a sequence.
---@field prefix?    string[] The keys before it; absent for a single key.

---@class rex.Binding
---@field key     string
---@field mode?   string
---@field action? string
---@field fn?     rex.KeyHandler
---@field args?   table
---@field source  string

---@class rex.Mode
---@field name      string
---@field exclusive boolean
---@field source    string

---@alias rex.ArgType "string" | "number" | "integer" | "boolean" | "object" | "array" | "any" | "string?" | "number?" | "integer?" | "boolean?" | "object?" | "array?" | "any?"

---@class rex.Action
---@field name         string
---@field title        string
---@field run          fun(ctx: rex.Context, args: table<string, any>): any
---@field description? string
---@field category?    string                                               Defaults to Actions.
---@field keywords?    string
---@field args?        table<string, rex.ArgType> | table                   Argument shorthand or a JSON Schema.
---@field repeats?     boolean

---@class rex.HostConfig
---@field label string
---@field id?   string
---@field icon? string

---@class rex.HostEndpoints: rex.HostConfig
---@field endpoints string[] Addresses tried in order.

---@class rex.HostEndpoint: rex.HostConfig
---@field endpoint string

---@alias rex.Host rex.HostEndpoints | rex.HostEndpoint

-- Settings are only used for resume rules today, under resume.trust.<program>
-- and resume.defaults. false removes a named item, such as a rule or a flag.
---@alias rex.SettingValue boolean | number | string | rex.resume.Rule | rex.resume.Flag | string[] | table

---@class rex.Match
---@field uuid  rex.PrefixMatcher             A UUID.
---@field id    rex.PrefixMatcher             1 to 128 letters, digits, and underscores.
---@field name  rex.PrefixMatcher             1 to 255 letters, digits, and _ . - @ : /, such as deploy/web. Never a flag or a path.
---@field any   rex.Matcher                   One nonempty argument that does not start with a dash. Requires detect = true.
---@field under fun(dir: string): rex.Matcher Matches paths below dir, which must be absolute or start with ~. Detection resolves relative paths from the program's working directory.

---@class rex.Matcher

-- Called with options, these matchers also take fixed text right before the value,
-- such as rex.match.uuid { prefix = "T-" }.
---@class rex.PrefixMatcher: rex.Matcher
---@overload fun(options?: { prefix?: string }): rex.Matcher

---@class rex.resume.Rule
---@field command (string | string[] | rex.Matcher)[] Program name or absolute path, or a list of names, then literals, alternatives, or matchers.
---@field flags?  table<string, rex.resume.Flag>      Flags Rex accepts on the original command line.
---@field dir?    string | string[] | false           Allowed directories and their descendants; false removes the restriction.
---@field detect? boolean                             Recognize a foreground program that does not report a resume command.
---@field run?    string[]                            Literal command to run when a detected program resumes. Requires detect = true.
---@field except? string | string[] | false           Reject these first positional arguments after skipping flags and their values. Requires flags when set.
---@field env?    rex.resume.Env | false              Variables to set again from the environment the program was started with; false keeps none.

-- "keep" and "drop" control whether the flag is replayed. "refuse", like false,
-- stops a program started with the flag from resuming. A table can name the word as action.
---@alias rex.resume.FlagAction "keep" | "drop" | "refuse"
---@alias rex.resume.Flag false | rex.resume.FlagAction | rex.resume.FlagWithValues | { action: rex.resume.FlagAction, values?: rex.resume.FlagValues }
---@alias rex.resume.FlagValues 1 | "optional" | "many" | "none"                                                                                        "none" is the same as giving no values.

---@class rex.resume.FlagWithValues
---@field [1]     rex.resume.FlagAction
---@field values? rex.resume.FlagValues Defaults to no values. "optional" and "many" stop at the next flag.

-- Keyed by variable name. "keep" brings the variable back when the program resumes; "drop", like false, leaves it out.
---@alias rex.resume.Env table<string, "keep" | "drop" | false>

---@alias rex.LogLevel "debug"|"info"|"warn"|"error"
---@alias rex.Direction "horizontal"|"vertical"
---@alias rex.Side "before"|"after"

-- Bounds are fractions of the window: { x, y, width, height }, from the top left.
-- For a centered 90% float, use { 0.05, 0.05, 0.9, 0.9 }.
---@alias rex.Bounds [number, number, number, number] | { x: number, y: number, w: number, h: number }

---@class rex.BlockSpec
---@field flavor   string                      For example, com.superlogical.terminal.shell.
---@field label?   string
---@field options? rex.TerminalOptions | table Options depend on the flavor.

---@alias rex.Layout rex.BlockLayout | rex.SplitLayout

---@class rex.BlockLayout
---@field block rex.BlockSpec

---@class rex.SplitLayout
---@field split rex.SplitSpec

---@class rex.SplitSpec
---@field direction rex.Direction
---@field ratio?    number        Share given to before, between 0 and 1; defaults to 0.5.
---@field before    rex.Layout
---@field after     rex.Layout

---@class rex.LayoutBuilder
---@field block      fun(spec: rex.BlockSpec): rex.BlockLayout
---@field horizontal fun(ratio: number, before: rex.Layout, after: rex.Layout): rex.SplitLayout
---@field vertical   fun(ratio: number, before: rex.Layout, after: rex.Layout): rex.SplitLayout

---@class rex.ExecOptions
---@field cwd?       string
---@field env?       table<string, string | false> false removes a variable.
---@field clear_env? boolean
---@field stdin?     string
---@field timeout?   number                        Seconds before SIGTERM, followed by SIGKILL after two more seconds.
---@field stdout?    boolean                       false discards output; otherwise it is captured.
---@field stderr?    boolean
---@field text?      boolean                       false preserves CRLF on Windows.

---@class rex.ExecStartOptions
---@field cwd?       string
---@field env?       table<string, string | false>
---@field clear_env? boolean
---@field stdin?     string | true                 true keeps stdin open for handle:write().
---@field timeout?   number
---@field stdout?    boolean | fun(data: string)   Callback chunks may end mid-line.
---@field stderr?    boolean | fun(data: string)
---@field text?      boolean
---@field detach?    boolean                       Let the process outlive the action, handler, timer, or script that started it.

---@class rex.ExecResult
---@field code       integer Exit code, or -1 when a signal ends the process.
---@field signal?    string
---@field stdout     string
---@field stderr     string
---@field timed_out? true    Set when timeout stopped the command.
---@field ok         boolean True for exit code 0 without a timeout.

---@class rex.Exec
---@overload fun(argv: string[], opts?: rex.ExecOptions): rex.ExecResult?, string?
---@field start fun(argv: string[], opts?: rex.ExecStartOptions): rex.ProcessHandle?, string?

---@class rex.ProcessHandle
---@field pid         integer
---@field wait        fun(self: rex.ProcessHandle, seconds?: number): rex.ExecResult?, string? A wait timeout does not kill the process.
---@field write       fun(self: rex.ProcessHandle, data: string): true?, string?
---@field close_stdin fun(self: rex.ProcessHandle)
---@field kill        fun(self: rex.ProcessHandle, signal?: string | integer)                  Defaults to SIGTERM.
---@field running     fun(self: rex.ProcessHandle): boolean

---@class rex.Timer
---@field cancel fun(self: rex.Timer)
---@field active fun(self: rex.Timer): boolean

---@class rex.Json
---@field encode fun(value: any, opts?: { indent?: boolean }): string?, string?
---@field decode fun(text: string): any, string?                                JSON null becomes nil, and a null in an array is dropped.

-- Event names remain open to plugins and future Rex versions.
---@alias rex.EventName
--- | string
--- | "window_created"
--- | "window_closed"
--- | "window_label_changed"
--- | "active_window_changed"
--- | "block_created"
--- | "block_closed"
--- | "block_owner_changed"
--- | "session_label_changed"
--- | "session_view_changed"
--- | "client_connected"
--- | "client_disconnected"
--- | "client_connection_changed"
--- | "creator_changed"
--- | "block_event"
--- | "terminal.child_exited"
--- | "terminal.pwd_changed"
--- | "terminal.title_changed"
--- | "terminal.bell"
--- | "terminal.process_changed"
--- | "terminal.desktop_notification"
--- | "terminal.progress_report"
--- | "terminal.clipboard_written"
--- | "terminal.ports_changed"
--- | "terminal.selection_copied"
--- | "terminal.size_changed"
--- | "terminal.url_clicked"
--- | "terminal.program_status_changed"
--- | "terminal.program_status_removed"
--- | "terminal.program_resume_changed"
--- | "session_created"
--- | "session_destroyed"
--- | "client_joined"
--- | "client_left"
--- | "client_changed"
--- | "keymap_changed"
--- | "hosts_changed"
--- | "tailscale_status_changed"

---@class rex.Event: { [string]: any }
---@field type          string Terminal events have type block_event.
---@field session_id?   string
---@field payload       table  Event-specific fields are also available directly on the event.
---@field block_id?     string
---@field creator_name? string
---@field name?         string Block event name without the creator prefix.

-- Session methods fill session_id from the action or script context.
-- Other IDs must be supplied explicitly. Remote server handles fill in no IDs.
---@class rex.Session
---@field view                  fun(args?: rex.session.Args): rex.SessionView?, string?
---@field list_blocks           fun(args?: rex.session.Args): rex.session.ListBlocksResult?, string?
---@field list_clients          fun(args?: rex.session.Args): rex.session.ListClientsResult?, string?
---@field describe_block        fun(args: rex.session.BlockArgs): rex.session.DescribeBlockResult?, string?
---@field new_window            fun(args: rex.session.NewWindowArgs): rex.session.NewWindowResult?, string?
---@field new_split             fun(args: rex.session.NewSplitArgs): rex.session.NewSplitResult?, string?
---@field new_block             fun(args: rex.session.NewBlockArgs): rex.session.NewBlockResult?, string?
---@field new_layer             fun(args: rex.session.NewLayerArgs): rex.session.NewLayerResult?, string?
---@field close_window          fun(args?: rex.session.CloseWindowArgs): rex.Revision?, string?
---@field close_layer           fun(args: rex.session.LayerArgs): rex.Revision?, string?
---@field move_block            fun(args: rex.session.MoveBlockArgs): rex.session.MoveBlockResult?, string?
---@field swap_blocks           fun(args: rex.session.SwapBlocksArgs): rex.Revision?, string?
---@field detach_block          fun(args: rex.session.BlockArgs): rex.Revision?, string?
---@field float_block           fun(args: rex.session.FloatBlockArgs): rex.session.FloatBlockResult?, string?
---@field zoom_block            fun(args?: rex.session.ZoomBlockArgs): rex.session.ZoomBlockResult?, string?
---@field resize_pane           fun(args: rex.session.ResizePaneArgs): rex.Revision?, string?
---@field resize_layer          fun(args: rex.session.ResizeLayerArgs): rex.Revision?, string?
---@field raise_layer           fun(args: rex.session.LayerOrderArgs): rex.Revision?, string?
---@field lower_layer           fun(args: rex.session.LayerOrderArgs): rex.Revision?, string?
---@field set_layer_state       fun(args: rex.session.SetLayerStateArgs): rex.Revision?, string?
---@field own_block             fun(args?: rex.session.OwnBlockArgs): rex.session.BlockOwnersResult?, string?
---@field disown_block          fun(args?: rex.session.DisownBlockArgs): rex.session.BlockOwnersResult?, string?
---@field move_window           fun(args: rex.session.MoveWindowArgs): rex.Revision?, string?
---@field focus_block           fun(args: rex.session.BlockArgs): rex.Revision?, string?
---@field focus_window          fun(args: rex.session.WindowArgs): rex.Revision?, string?
---@field focus_direction       fun(args: rex.session.FocusDirectionArgs): rex.Revision?, string?
---@field focus_next_pane       fun(args?: rex.session.FocusCycleArgs): rex.Revision?, string?
---@field focus_previous_pane   fun(args?: rex.session.FocusCycleArgs): rex.Revision?, string?
---@field focus_next_window     fun(args?: rex.session.FocusCycleArgs): rex.Revision?, string?
---@field focus_previous_window fun(args?: rex.session.FocusCycleArgs): rex.Revision?, string?
---@field set_label             fun(args?: rex.session.SetLabelArgs): rex.Revision?, string?
---@field set_window_label      fun(args: rex.session.SetWindowLabelArgs): rex.Revision?, string?
---@field set_block_label       fun(args: rex.session.SetBlockLabelArgs): rex.Revision?, string?
---@field attach                fun(args?: rex.session.Args): rex.session.AttachResult?, string?
---@field detach                fun(args?: rex.session.Args): table?, string?
---@field help                  fun(args?: rex.session.Args): table?, string?

-- Block calls fill session_id and block_id from the current context.
-- Method parameters go beside the IDs, { block_id = id, data = "hello" },
-- or inside args, { block_id = id, args = { data = "hello" } }.
---@class rex.Block
---@field call rex.BlockCall

---@class rex.BlockCall
---@overload fun(creator: "com.superlogical.terminal", method: "format", args?: rex.terminal.FormatCallArgs | rex.terminal.FormatCall): rex.terminal.FormatResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "process", args?: rex.terminal.CallArgs): rex.terminal.ProcessResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "pwd", args?: rex.terminal.CallArgs): rex.terminal.PwdResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "title", args?: rex.terminal.CallArgs): rex.terminal.TitleResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "size", args?: rex.terminal.CallArgs): rex.terminal.SizeResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "write", args: rex.terminal.WriteCallArgs | rex.terminal.WriteCall): rex.terminal.WriteResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "reset", args?: rex.terminal.CallArgs): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "clear", args?: rex.terminal.CallArgs): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "resize", args: rex.terminal.ResizeCallArgs | rex.terminal.ResizeCall): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "set_theme", args?: rex.terminal.SetThemeCallArgs | rex.terminal.SetThemeCall): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "program_status", args?: rex.terminal.CallArgs): rex.terminal.ProgramStatusResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "program_resume_records", args?: rex.terminal.CallArgs): rex.terminal.ProgramResumeRecordsResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "list_dir", args?: rex.terminal.ListDirCallArgs | rex.terminal.ListDirCall): rex.terminal.ListDirResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "download_begin", args: rex.terminal.DownloadCallArgs | rex.terminal.DownloadCall): rex.terminal.DownloadResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "upload_begin", args: rex.terminal.UploadCallArgs | rex.terminal.UploadCall): rex.terminal.UploadResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "input_mode", args?: rex.terminal.CallArgs): rex.terminal.InputModeResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "modes", args?: rex.terminal.CallArgs): rex.terminal.ModesResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "ports", args?: rex.terminal.CallArgs): rex.terminal.PortsResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "blob_read", args?: rex.terminal.ReadCallArgs | rex.terminal.ReadCall): rex.terminal.ReadResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "clipboard_read", args?: rex.terminal.ReadCallArgs | rex.terminal.ReadCall): rex.terminal.ReadResult?, string?
---@overload fun(creator: string, method: string, args?: table): table?, string?

---@class rex.On
---@overload fun(event: "terminal.bell" | "com.superlogical.terminal.bell", handler: fun(ctx: rex.Context, ev: rex.terminal.BellEvent))
---@overload fun(event: "terminal.child_exited" | "com.superlogical.terminal.child_exited", handler: fun(ctx: rex.Context, ev: rex.terminal.ChildExitedEvent))
---@overload fun(event: "terminal.clipboard_written" | "com.superlogical.terminal.clipboard_written", handler: fun(ctx: rex.Context, ev: rex.terminal.ClipboardWrittenEvent))
---@overload fun(event: "terminal.desktop_notification" | "com.superlogical.terminal.desktop_notification", handler: fun(ctx: rex.Context, ev: rex.terminal.DesktopNotificationEvent))
---@overload fun(event: "terminal.ports_changed" | "com.superlogical.terminal.ports_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.PortsChangedEvent))
---@overload fun(event: "terminal.process_changed" | "com.superlogical.terminal.process_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.ProcessChangedEvent))
---@overload fun(event: "terminal.program_status_changed" | "com.superlogical.terminal.program_status_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.ProgramStatusChangedEvent))
---@overload fun(event: "terminal.program_status_removed" | "com.superlogical.terminal.program_status_removed", handler: fun(ctx: rex.Context, ev: rex.terminal.ProgramStatusRemovedEvent))
---@overload fun(event: "terminal.program_resume_changed" | "com.superlogical.terminal.program_resume_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.ProgramResumeChangedEvent))
---@overload fun(event: "terminal.progress_report" | "com.superlogical.terminal.progress_report", handler: fun(ctx: rex.Context, ev: rex.terminal.ProgressReportEvent))
---@overload fun(event: "terminal.pwd_changed" | "com.superlogical.terminal.pwd_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.PwdChangedEvent))
---@overload fun(event: "terminal.selection_copied" | "com.superlogical.terminal.selection_copied", handler: fun(ctx: rex.Context, ev: rex.terminal.SelectionCopiedEvent))
---@overload fun(event: "terminal.size_changed" | "com.superlogical.terminal.size_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.SizeChangedEvent))
---@overload fun(event: "terminal.title_changed" | "com.superlogical.terminal.title_changed", handler: fun(ctx: rex.Context, ev: rex.terminal.TitleChangedEvent))
---@overload fun(event: "terminal.url_clicked" | "com.superlogical.terminal.url_clicked", handler: fun(ctx: rex.Context, ev: rex.terminal.UrlClickedEvent))
---@overload fun(event: rex.EventName, handler: fun(ctx: rex.Context, ev: rex.Event))

---@class rex.Wait
---@overload fun(event: "terminal.bell" | "com.superlogical.terminal.bell", filter?: table | (fun(ev: rex.terminal.BellEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.BellEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.child_exited" | "com.superlogical.terminal.child_exited", filter?: table | (fun(ev: rex.terminal.ChildExitedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ChildExitedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.clipboard_written" | "com.superlogical.terminal.clipboard_written", filter?: table | (fun(ev: rex.terminal.ClipboardWrittenEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ClipboardWrittenEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.desktop_notification" | "com.superlogical.terminal.desktop_notification", filter?: table | (fun(ev: rex.terminal.DesktopNotificationEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.DesktopNotificationEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.ports_changed" | "com.superlogical.terminal.ports_changed", filter?: table | (fun(ev: rex.terminal.PortsChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.PortsChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.process_changed" | "com.superlogical.terminal.process_changed", filter?: table | (fun(ev: rex.terminal.ProcessChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProcessChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_status_changed" | "com.superlogical.terminal.program_status_changed", filter?: table | (fun(ev: rex.terminal.ProgramStatusChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramStatusChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_status_removed" | "com.superlogical.terminal.program_status_removed", filter?: table | (fun(ev: rex.terminal.ProgramStatusRemovedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramStatusRemovedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_resume_changed" | "com.superlogical.terminal.program_resume_changed", filter?: table | (fun(ev: rex.terminal.ProgramResumeChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramResumeChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.progress_report" | "com.superlogical.terminal.progress_report", filter?: table | (fun(ev: rex.terminal.ProgressReportEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgressReportEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.pwd_changed" | "com.superlogical.terminal.pwd_changed", filter?: table | (fun(ev: rex.terminal.PwdChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.PwdChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.selection_copied" | "com.superlogical.terminal.selection_copied", filter?: table | (fun(ev: rex.terminal.SelectionCopiedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.SelectionCopiedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.size_changed" | "com.superlogical.terminal.size_changed", filter?: table | (fun(ev: rex.terminal.SizeChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.SizeChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.title_changed" | "com.superlogical.terminal.title_changed", filter?: table | (fun(ev: rex.terminal.TitleChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.TitleChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.url_clicked" | "com.superlogical.terminal.url_clicked", filter?: table | (fun(ev: rex.terminal.UrlClickedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.UrlClickedEvent?, rex.Context | "timeout"
---@overload fun(event: rex.EventName, filter?: table | (fun(ev: rex.Event, ctx: rex.Context): boolean), timeout?: number): rex.Event?, rex.Context | "timeout"

---@class rex.terminal.BellEvent: rex.Event

---@class rex.terminal.ChildExitedEvent: rex.Event
---@field exit_code integer
---@field error?    string

---@class rex.terminal.ClipboardWrittenEvent: rex.Event
---@field text?  string
---@field id?    integer
---@field bytes? integer

---@class rex.terminal.DesktopNotificationEvent: rex.Event
---@field title string
---@field body  string

-- Carries the whole list, the same reply the ports method gives; at most one a second per terminal.
---@class rex.terminal.PortsChangedEvent: rex.Event, rex.terminal.PortsResult

---@class rex.terminal.ProcessChangedEvent: rex.Event
---@field generation  integer
---@field foreground? rex.ProcessInfo
---@field ancestors?  rex.ProcessInfo[]

---@class rex.terminal.ProgramStatusChangedEvent: rex.Event
---@field id     string
---@field record rex.ProgramStatus
---@field reason string

---@class rex.terminal.ProgramStatusRemovedEvent: rex.Event
---@field ids    string[]
---@field reason string

-- Carries the whole new list, so replace the one you hold whatever the reason.
---@class rex.terminal.ProgramResumeChangedEvent: rex.Event
---@field records rex.ProgramResumeSummary[] Call program_resume_records for the commands and environment variables.
---@field reason  string                     Known reasons include report, clear, rejected, owner_exited, rules_changed, and detected.

---@class rex.terminal.ProgressReportEvent: rex.Event
---@field state     string
---@field progress? integer

---@class rex.terminal.PwdChangedEvent: rex.Event
---@field pwd    string
---@field owner? rex.ProcessOwner

---@class rex.terminal.SelectionCopiedEvent: rex.Event
---@field text?  string
---@field id?    integer
---@field bytes? integer

---@class rex.terminal.SizeChangedEvent: rex.Event
---@field columns        integer
---@field rows           integer
---@field cell_width_px  integer
---@field cell_height_px integer
---@field owner          table
---@field principal?     rex.Principal

---@class rex.terminal.TitleChangedEvent: rex.Event
---@field title  string
---@field owner? rex.ProcessOwner

---@class rex.terminal.UrlClickedEvent: rex.Event
---@field url string

---@class rex.Revision
---@field revision integer

---@class rex.BlockInfo
---@field block_id?     string
---@field label         string
---@field creator_name? string
---@field flavor?       string
---@field host_id?      string
---@field placement     string
---@field window_id?    string
---@field owner?        string

---@class rex.SessionView
---@field revision          integer
---@field session_id?       string
---@field label?            string
---@field active_window_id? string
---@field windows?          rex.Window[]

-- A window has one zoom for its tiled layout and one for its floating layers.
---@class rex.Window
---@field window_id?             string
---@field label?                 string
---@field focused_block_id?      string
---@field zoomed_block_id?       string      The focused block, when zoomed. Unless it is tiled_zoomed_block_id, it is in a floating layer and drawn in front of every layer.
---@field tiled_zoomed_block_id? string      The zoomed block of the tiled layout, drawn behind the floating layers.
---@field layers?                rex.Layer[]

---@class rex.Layer
---@field layer_id? string
---@field kind      string
---@field bounds    rex.Bounds
---@field state?    string           "minimized", or absent for a normal layer; draw unknown states as normal.
---@field layout?   rex.ViewNode
---@field blocks?   rex.LayerBlock[]

---@class rex.ViewNode
---@field rect      number[]
---@field block_id? string
---@field split?    rex.ViewSplit

---@class rex.ViewSplit
---@field split_id? string
---@field direction "horizontal" | "vertical"
---@field ratio     number
---@field before    rex.ViewNode
---@field after     rex.ViewNode

---@class rex.LayerBlock
---@field block_id?     string
---@field label?        string
---@field creator_name? string
---@field flavor?       string
---@field host_id?      string
---@field owner?        string

---@class rex.ProcessInfo
---@field pid           integer
---@field user_id       integer
---@field user?         string
---@field name          string
---@field path?         string
---@field invoked_path? string
---@field argv0?        string
---@field script?       string
---@field cwd?          string  Unavailable when the process directory cannot be read.

---@class rex.ProcessOwner
---@field pid  integer
---@field name string

---@class rex.ExitStatus
---@field exit_code integer
---@field error?    string

---@class rex.TerminalOptions
---@field shell?         string                                 Use "none" to run command directly.
---@field command?       string[]                               Omit to start an interactive shell.
---@field args?          string[]                               Deprecated; use command.
---@field login?         boolean
---@field interactive?   boolean
---@field cwd?           string                                 Empty or invalid directories fall back to the user home.
---@field path_prepend?  string[]
---@field env?           table<string, string | number | false> A string or number sets a variable; false removes it.
---@field size?          rex.TerminalSize
---@field theme?         rex.TerminalTheme
---@field initial_input? string                                 Sent literally, without an added newline.
---@field exit?          rex.TerminalExitOptions

---@class rex.TerminalSize
---@field columns         integer
---@field rows            integer
---@field cell_width_px?  integer
---@field cell_height_px? integer

---@class rex.TerminalTheme
---@field foreground? string
---@field background? string
---@field cursor?     string
---@field palette?    string[]
---@field scheme?     string

---@class rex.TerminalExitOptions
---@field on_completion?           boolean
---@field quick_exit_threshold_ms? integer

---@class rex.ConnectedClient
---@field client_id?          string
---@field principal           rex.Principal
---@field info?               rex.ClientMetadata
---@field connected_at        string
---@field connection_state?   string
---@field connection_lost_at? string

---@class rex.Principal
---@field kind         string
---@field transport    string
---@field display      string
---@field remote_addr? string
---@field uid?         integer
---@field gid?         integer
---@field pid?         integer
---@field sid?         string
---@field user_id?     string
---@field login_name?  string
---@field node?        string
---@field tags?        string[]
---@field path?        string[]

---@class rex.ClientMetadata
---@field kind?     string
---@field platform? string
---@field name?     string
---@field version?  string
---@field label?    string

---@class rex.BlockApi
---@field events?  table
---@field methods? table<string, rex.BlockMethod>

---@class rex.BlockMethod
---@field description?   string
---@field input_schema?  any
---@field output_schema? any
---@field actions?       rex.BlockAction[]

---@class rex.BlockAction
---@field name         string
---@field title        string
---@field description? string
---@field category?    string
---@field keywords?    string
---@field args?        any
---@field repeats?     boolean

---@class rex.ProgramStatus
---@field id?            string
---@field state          string
---@field kind?          string
---@field progress?      integer
---@field app?           string
---@field effective_app? string
---@field title?         string
---@field msg?           string
---@field updated_at     string
---@field owner?         rex.ProcessOwner

---@class rex.ProgramResumeSummary
---@field owner             rex.ProcessOwner The name is empty if the process exited before Rex read it.
---@field program           string           The command's program, such as claude.
---@field cwd?              string           Absent when unknown; the program then starts where a new shell would.
---@field reported_at       string           RFC 3339 timestamp.
---@field source?           string           "detected" when a detect rule found the program; absent for a program's own report.
---@field chosen?           true             The record a restart of the terminal would resume.
---@field trusted?          true             A resume rule names the command, so Rex runs it without asking.
---@field rule?             string           The rule that trusts the record, such as claude.
---@field untrusted_reason? string           Such as no_rule or dir_not_allowed; treat a reason you don't know as untrusted.

---@class rex.ProgramResumeRecord: rex.ProgramResumeSummary
---@field command           string[] Resume command. Arguments can contain secrets.
---@field reported_command? string[] The reported command, when it differs from the resume command. It can hold a secret.
---@field env?              string[] NAME=value variables a restart would set, sorted by name; only on a trusted record. Values can hold secrets.

---@class rex.DirectoryEntry
---@field name     string
---@field symlink? boolean
---@field file?    boolean

---@class rex.TerminalDesiredSize
---@field client_id? string
---@field columns    integer
---@field rows       integer
---@field updated_at string

---@class rex.session.Args
---@field session_id? string

---@class rex.session.CreationArgs: rex.session.Args
---@field idempotency_key? string Up to 128 bytes. Retrying the same method with this key shortly after success returns the original result.

---@class rex.session.BlockArgs
---@field session_id? string
---@field block_id    string

---@class rex.session.WindowArgs
---@field session_id? string
---@field window_id   string

---@class rex.session.LayerArgs
---@field session_id? string
---@field layer_id    string

---@class rex.session.FocusCycleArgs
---@field session_id? string
---@field wrap?       boolean

---@class rex.session.LayerOrderArgs
---@field session_id?        string
---@field layer_id           string
---@field relative_layer_id? string

---@class rex.session.SetLayerStateArgs
---@field session_id? string
---@field layer_id    string
---@field state       "normal" | "minimized" Only a floating layer can be minimized.
---@field focus?      boolean                Also raise and focus the layer; needs state "normal".

---@class rex.session.OwnBlockArgs
---@field session_id? string
---@field block_ids?  string[]           Omit or leave empty for every block in the session.
---@field mode?       "take" | "request" take, the default, claims at once; request claims only blocks without an owner.

---@class rex.session.DisownBlockArgs
---@field session_id? string
---@field block_ids?  string[] Omit or leave empty for every block in the session.

---@class rex.session.BlockOwnersResult
---@field blocks? rex.BlockOwner[]

---@class rex.BlockOwner
---@field block_id? string
---@field owner?    string

---@class rex.session.ListBlocksResult
---@field blocks? rex.BlockInfo[]

---@class rex.session.ListClientsResult
---@field clients? rex.ConnectedClient[]

---@class rex.session.DescribeBlockResult
---@field block rex.BlockInfo
---@field api?  rex.BlockApi

---@class rex.session.NewWindowArgs: rex.session.CreationArgs
---@field window_label? string
---@field layout        rex.Layout
---@field focus?        boolean

---@class rex.session.NewWindowResult
---@field window_id? string
---@field block_ids? string[]
---@field revision   integer

---@class rex.session.NewSplitArgs: rex.session.CreationArgs
---@field anchor_id? string
---@field window_id? string
---@field direction  "horizontal" | "vertical"
---@field side       "before" | "after"
---@field ratio?     number
---@field layout     rex.Layout
---@field focus?     boolean

---@class rex.session.NewSplitResult
---@field anchor_id? string
---@field block_ids? string[]
---@field split_ids? string[]
---@field revision   integer

---@class rex.session.NewBlockArgs: rex.session.CreationArgs
---@field flavor   string
---@field options? any
---@field label?   string

---@class rex.session.NewBlockResult
---@field block_id? string
---@field revision  integer

---@class rex.session.NewLayerArgs: rex.session.CreationArgs
---@field window_id? string
---@field bounds     rex.Bounds
---@field layout     rex.Layout
---@field focus?     boolean

---@class rex.session.NewLayerResult
---@field layer_id?  string
---@field block_ids? string[]
---@field revision   integer

---@class rex.session.CloseWindowArgs
---@field session_id? string
---@field window_id?  string
---@field undoable?   boolean Keep the blocks running for about a minute, so client.undo_close can bring the window back; only for a client attached to the session.

---@class rex.session.MoveBlockArgs
---@field session_id?     string
---@field block_id        string
---@field anchor_block_id string
---@field direction?      "horizontal" | "vertical"
---@field side?           "before" | "after"
---@field ratio?          number

---@class rex.session.MoveBlockResult
---@field created_split_id? string
---@field removed_split_id? string
---@field revision          integer

---@class rex.session.SwapBlocksArgs
---@field session_id?    string
---@field block_id       string
---@field other_block_id string

---@class rex.session.FloatBlockArgs
---@field session_id? string
---@field block_id    string
---@field bounds      rex.Bounds

---@class rex.session.FloatBlockResult
---@field layer_id? string
---@field revision  integer

---@class rex.session.ZoomBlockArgs
---@field session_id? string
---@field block_id?   string
---@field window_id?  string
---@field zoom?       boolean

---@class rex.session.ZoomBlockResult
---@field block_id? string
---@field zoomed    boolean
---@field revision  integer

---@class rex.session.ResizePaneArgs
---@field session_id?     string
---@field direction       "horizontal" | "vertical"
---@field before_block_id string
---@field after_block_id  string
---@field ratio           number

---@class rex.session.ResizeLayerArgs
---@field session_id? string
---@field layer_id    string
---@field bounds      rex.Bounds

---@class rex.session.MoveWindowArgs
---@field session_id?       string
---@field window_id         string
---@field before_window_id? string

---@class rex.session.FocusDirectionArgs
---@field session_id? string
---@field direction   "left" | "right" | "up" | "down"
---@field wrap?       boolean

---@class rex.session.SetLabelArgs
---@field session_id? string
---@field label?      string

---@class rex.session.SetWindowLabelArgs
---@field session_id? string
---@field window_id   string
---@field label?      string

---@class rex.session.SetBlockLabelArgs
---@field session_id? string
---@field block_id    string
---@field label?      string

---@class rex.session.AttachResult
---@field client_id string
---@field view      rex.SessionView

---@class rex.terminal.FormatCall
---@field session_id? string
---@field block_id?   string
---@field args?       rex.terminal.FormatCallArgs

---@class rex.terminal.FormatResult
---@field content string
---@field id?     integer
---@field total?  integer
---@field eof?    boolean

---@class rex.terminal.CallArgs
---@field session_id? string
---@field block_id?   string

---@class rex.terminal.ProcessResult
---@field last_exit?  rex.ExitStatus    Absent while the terminal program is still running.
---@field child?      rex.ProcessInfo
---@field foreground? rex.ProcessInfo   Absent when the foreground process cannot be inspected.
---@field ancestors?  rex.ProcessInfo[]
---@field home?       string

---@class rex.terminal.PwdResult
---@field pwd?   string           A file:// URL for OSC 7, or a plain path otherwise.
---@field owner? rex.ProcessOwner

---@class rex.terminal.TitleResult
---@field title  string
---@field owner? rex.ProcessOwner

---@class rex.terminal.SizeResult
---@field columns        integer
---@field rows           integer
---@field cell_width_px  integer
---@field cell_height_px integer
---@field owner?         string
---@field desired        rex.TerminalDesiredSize[]

---@class rex.terminal.WriteCall
---@field session_id? string
---@field block_id?   string
---@field args        rex.terminal.WriteCallArgs

---@class rex.terminal.WriteResult
---@field bytes_written integer

---@class rex.terminal.ResizeCall
---@field session_id? string
---@field block_id?   string
---@field args        rex.TerminalSize

---@class rex.terminal.ResizeCallArgs: rex.terminal.CallArgs, rex.TerminalSize

---@class rex.terminal.SetThemeCall
---@field session_id? string
---@field block_id?   string
---@field args?       rex.TerminalTheme

---@class rex.terminal.SetThemeCallArgs: rex.terminal.CallArgs, rex.TerminalTheme

---@class rex.terminal.ProgramStatusResult
---@field records rex.ProgramStatus[]

---@class rex.terminal.ProgramResumeRecordsResult
---@field records rex.ProgramResumeRecord[] Newest report first; empty when the terminal has none.

---@class rex.terminal.ListDirCall
---@field session_id? string
---@field block_id?   string
---@field args?       rex.terminal.ListDirCallArgs

---@class rex.terminal.ListDirResult
---@field path      string
---@field home      string
---@field status    string
---@field entries?  rex.DirectoryEntry[]
---@field truncated boolean

---@class rex.terminal.DownloadArgs
---@field ref            string A new lowercase UUID prefixed with "download:".
---@field path           string Relative paths start in the foreground process's working directory.
---@field if_none_match? string Version from a previous download of the same path.

---@class rex.terminal.DownloadCallArgs: rex.terminal.CallArgs, rex.terminal.DownloadArgs

---@class rex.terminal.DownloadCall: rex.terminal.CallArgs
---@field args rex.terminal.DownloadArgs

---@class rex.terminal.DownloadResult
---@field path           string  Absolute path.
---@field name           string  Filename.
---@field size           integer Size in bytes when the file was opened.
---@field modified_at    string  RFC 3339 timestamp.
---@field version?       string  Cache this version for a later if_none_match request.
---@field ticket?        string  Single-use data stream ticket. Absent when not_modified is true.
---@field expires_in_ms? integer Ticket lifetime.
---@field not_modified?  boolean True when the cached copy is current.

---@class rex.terminal.UploadArgs
---@field ref    string  A new lowercase UUID prefixed with "upload:".
---@field name   string  Filename.
---@field size   integer Exact size in bytes.
---@field batch? string  Groups files whose paths Rex pastes together.
---@field index? integer Zero-based position in the batch.
---@field count? integer Number of files in the batch. Required with batch.

---@class rex.terminal.UploadCallArgs: rex.terminal.CallArgs, rex.terminal.UploadArgs

---@class rex.terminal.UploadCall: rex.terminal.CallArgs
---@field args rex.terminal.UploadArgs

---@class rex.terminal.UploadResult
---@field ticket        string  Single-use data stream ticket.
---@field expires_in_ms integer Ticket lifetime.

---@class rex.terminal.ReadCall
---@field session_id? string
---@field block_id?   string
---@field args?       rex.terminal.ReadCallArgs

-- The server keeps a blob for about five minutes and a clipboard copy for about a minute.
---@class rex.terminal.ReadResult
---@field id    integer Send it in later requests so every part comes from the same result.
---@field data  string  Starts at offset and never ends partway through a character.
---@field total integer Length of the whole result in bytes.
---@field eof   boolean

---@class rex.terminal.InputModeResult
---@field echo      boolean Usually off while a program reads a password.
---@field canonical boolean Input arrives a line at a time.
---@field signals   boolean Keys such as Ctrl+C send signals.

---@class rex.terminal.ModesResult
---@field screen string             "primary" or "alternate"; treat other values as primary.
---@field modes? rex.TerminalMode[] ANSI modes first, then DEC private modes, each by number.

---@class rex.TerminalMode
---@field name     string  Ghostty's name, such as bracketed_paste.
---@field number   integer
---@field ansi?    boolean Absent for a DEC private mode.
---@field set      boolean
---@field default? boolean Absent when the mode starts off.

---@class rex.terminal.PortsResult
---@field status     string              "ok", "partial", or "unsupported"; treat other values as partial.
---@field ports      rex.ListeningPort[] Sorted by port, then address.
---@field processes  rex.ProcessInfo[]   The processes that hold the ports, sorted by pid.
---@field truncated? boolean
---@field id?        integer             With truncated; read the whole reply with blob_read.

---@class rex.ListeningPort
---@field port          integer
---@field address       string  An IP literal without brackets, such as 127.0.0.1 or ::.
---@field protocol      string  "tcp" today; skip unknown protocols.
---@field first_seen_at string  RFC 3339 timestamp.
---@field pid?          integer Absent when the holder is unknown, such as a server started with sudo.

---@class rex.terminal.ReadCallArgs: rex.terminal.CallArgs
---@field id?        integer Zero or absent reads the newest result.
---@field offset?    integer Bytes from the start of the result.
---@field max_bytes? integer Defaults to 49152 and is capped at 983040.

---@class rex.terminal.FormatCallArgs: rex.terminal.CallArgs
---@field format?                 string
---@field trim?                   boolean
---@field unwrap?                 boolean
---@field extra_charsets?         boolean
---@field extra_cursor?           boolean
---@field extra_hyperlink?        boolean
---@field extra_keyboard?         boolean
---@field extra_kitty_keyboard?   boolean
---@field extra_modes?            boolean
---@field extra_palette?          boolean
---@field extra_protection?       boolean
---@field extra_pwd?              boolean
---@field extra_scrolling_region? boolean
---@field extra_style?            boolean
---@field extra_tabstops?         boolean
---@field max_bytes?              integer

---@class rex.terminal.WriteCallArgs: rex.terminal.CallArgs
---@field data string

---@class rex.terminal.ListDirCallArgs: rex.terminal.CallArgs
---@field path?   string
---@field prefix? string
---@field limit?  integer
---@field files?  boolean

---@type rex
rex = {}
