---@meta _

-- Editor definitions only; do not require this file from init.lua.
-- Lua API: https://www.superlogical.com/rex/docs/reference/lua
-- Custom UI: https://www.superlogical.com/rex/docs/customize/custom-ui
-- Resume rules: https://www.superlogical.com/rex/docs/customize/resume-rules
-- Checked against Rex 1.1.0-preview.3 (API 65).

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
---@field plugin      rex.PluginApi                                                                                Call it to declare a block plugin at config load time.
---@field set         fun(key: string, value: rex.SettingValue)                                                    Config at load time; an unknown key is a warning. Checked but ignored in scripts.
---@field match       rex.Match                                                                                    Argument matchers for resume rules.
---@field servers     fun(): string[]
---@field server      fun(label: string): rex.Server                                                               Remote calls need explicit session and block IDs. An unknown label raises an error.
---@field exec        rex.Exec
---@field fs          rex.Fs
---@field lock        fun(name: string): rex.Lock?, string?                                                        Returns nil, "busy" when the lock is held.
---@field text        rex.Text
---@field time        rex.Time
---@field time_left   fun(): number                                                                                Seconds remaining, or math.huge without a deadline.
---@field json        rex.Json
---@field profile     rex.Profile
---@field log         fun(level_or_message: rex.LogLevel | string, message?: string)                               With one argument, the level is info.
---@field on          rex.On                                                                                       Script only; register handlers at load time. init.lua ignores it with a warning.
---@field wait        rex.Wait                                                                                     Script only; timeout is in seconds.
---@field sleep       fun(seconds: number)                                                                         Pauses the calling action or script.
---@field stop        fun(code?: integer)                                                                          Script only; exits immediately, defaulting to status 0.
---@field after       fun(seconds: number, callback: fun(ctx: rex.Context)): rex.Timer                             Runs once. In init.lua, a zero delay schedules work after startup or reload.
---@field every       fun(seconds: number, callback: fun(ctx: rex.Context)): rex.Timer                             Script only; repeats until cancelled.
---@field args        table<string, any>                                                                           Script only; absent in init.lua.
---@field session_id? string                                                                                       Script only.
---@field block_id?   string                                                                                       Script only; absent without a target block.
---@field client_id?  string                                                                                       Script only. Set by -C or REX_CLIENT.

---@class rex.Server
---@field session rex.Session
---@field block   rex.Block
---@field call    rex.ServerCall Calls a server method by its full name. Supply any IDs it requires.

---@class rex.ServerCall
---@overload fun(method: "server.version", args?: table): rex.ServerVersion?, string?
---@overload fun(method: "focus_history.reverse", args?: rex.FocusHistoryArgs): rex.FocusHistoryResult?, string?
---@overload fun(method: "server.status", args?: table): rex.ServerStatus?, string?
---@overload fun(method: "server.plugin_restart", args: { name: string }): table?, string?
---@overload fun(method: "block_creator.list", args?: table): { generation?: integer, creators: rex.BlockCreator[] }?, string?
---@overload fun(method: string, args?: table): table?, string?

---@class rex.ServerVersion
---@field rex_version       string
---@field platform          string
---@field commit?           string
---@field built_at?         string
---@field dirty             boolean
---@field api_revision?     integer
---@field api_min_revision? integer

---@class rex.FocusHistoryArgs
---@field session_id?     string
---@field not_session_id? string
---@field window_id?      string
---@field not_window_id?  string
---@field cursor?         integer Continue from the previous result.

---@class rex.FocusHistoryResult
---@field reversed    boolean When false, all other fields are absent.
---@field cursor?     integer
---@field session_id? string
---@field window_id?  string
---@field block_id?   string

---@class rex.ServerStatus
---@field pid                 integer
---@field instance_id         string
---@field host_id?            string
---@field started_at          string
---@field exit_empty          boolean
---@field session_count       integer
---@field tailscale?          table
---@field pairing?            table
---@field api_revision?       integer
---@field api_min_revision?   integer
---@field config              table
---@field listeners?          table[]
---@field device_policy?      table
---@field plugins?            rex.PluginStatus[]
---@field plugins_generation? integer
---@field network_plugins?    rex.NetworkPluginStatus[]

---@class rex.PluginStatus
---@field name            string
---@field availability?   rex.Availability
---@field pid?            integer
---@field version?        string
---@field restarts?       integer
---@field last_error?     { message: string, plugin_message?: string, at?: string }
---@field creators?       string[]
---@field update_pending? boolean

-- auth_url is sent only to callers on the server's own socket.
---@class rex.NetworkPluginStatus
---@field network    string                                                                            The network's name and the scheme of its addresses, such as foo for foo://studio.
---@field addresses? string[]                                                                          As the user typed them.
---@field state      "starting" | "needs_login" | "needs_approval" | "running" | "failed" | "disabled"
---@field address?   string                                                                            Where callers on the network reach this machine, while running.
---@field auth_url?  string                                                                            The sign-in link while state is needs_login.
---@field error?     string

---@class rex.BlockCreator
---@field name          string
---@field title         string
---@field description   string
---@field host_id?      string
---@field flavors?      rex.BlockFlavor[]
---@field api           table
---@field features?     string[]
---@field plugin?       string
---@field availability? rex.Availability

---@class rex.BlockFlavor
---@field name            string
---@field flavor          string
---@field title           string
---@field description     string
---@field options_schema? any
---@field ui?             rex.BlockUi[]
---@field drag?           boolean         True if items can be dragged out of its blocks.
---@field drop?           rex.DropKind[]  What its blocks accept when items are dropped on them.
---@field open?           rex.OpenClaim[]

---@class rex.OpenClaim
---@field types string[]               MIME types or wildcards such as image/* and */*.
---@field rank? "default" | "fallback" Breaks ties between equally specific matches.
---@field many? boolean                Accepts several items in one call.

-- Listed in order of preference; skip kinds you don't know.
---@alias rex.BlockUi "terminal" | string

---@alias rex.DropKind "file" | "directory" | "data" | string

-- Omitted when available. Calls wait while starting and fail when unavailable.
---@class rex.Availability
---@field state     "starting" | "unavailable"
---@field reason    string
---@field message?  string
---@field retry_at? string                     RFC 3339 timestamp.

-- Client methods use ctx.client_id unless client_id is supplied explicitly.
-- action, key, keymap, reply, and set_script always act as the caller and refuse another client's ID, so scripts must use rex.call for them.
---@class rex.Client
---@field queue      fun(name: string, args?: table)                                                                                                                                                In a config action, runs after the action succeeds; immediate in scripts. Raises an error when no client can be asked.
---@field inspect    fun(args?: { client_id?: string }): { client: rex.ConnectedClient, actions?: rex.ClientAction[] }?, string?
---@field perform    fun(args: rex.client.PerformArgs): { performed_by: string, result?: any }?, string?
---@field list       fun(args?: { client_id?: string, session_id?: string, kinds?: string[] }): rex.session.ListClientsResult?, string?
---@field set_label  fun(args: { label: string }): table?, string?                                                                                                                                  Sets the calling config client's label. An empty label clears it.
---@field undo_close fun(args?: table): { session_id?: string, window_id?: string, block_id?: string }?, string?                                                                                    Reopens the calling config client's most recent undoable close.
---@field action     fun(args: rex.client.ActionArgs): { result?: any, client_actions: { action: string, args?: table } [], ordered_after?: string }?, string?
---@field key        fun(args: { session_id: string, key: rex.client.Key, block_id?: rex.BlockTarget, prefix?: string[] }): { handled: boolean }?, string?
---@field keymap     fun(args?: rex.client.KeymapArgs): rex.client.KeymapResult?, string?
---@field reply      fun(args: { call_id: string, result?: any, error?: { code: string, message: string } }): table?, string?
---@field set_script fun(args: { scripts: { name?: string, source: string } [] }): { bindings?: string[], all_keys?: boolean, diagnostics?: rex.client.Diagnostic[] }?, string?
---@field [string]   fun(args?: table): table?, string?                                                                                                                                             Other client methods are forwarded by name.

---@class rex.client.ActionRequest
---@field action      string
---@field args?       table
---@field session_id? string
---@field block_id?   rex.BlockTarget
---@field origin?     string

---@class rex.client.ActionArgs: rex.client.ActionRequest
---@field server?  string
---@field servers? { name: string, id: string } []

---@class rex.client.PerformArgs: rex.client.ActionRequest
---@field client_id?  string
---@field timeout_ms? integer Defaults to 10000, up to 30000.

---@class rex.client.Key
---@field key                 string
---@field mods                string
---@field consumed_mods       string
---@field text                string
---@field unshifted_codepoint integer
---@field composing           boolean
---@field action              string

---@alias rex.client.Binding { keys: string[], action: string, args?: table, mode?: string, source?: string }
---@alias rex.client.BindingLayer { name: string, bindings?: rex.client.Binding[], removals?: { keys: string[], action?: string, mode?: string }[] }
---@alias rex.client.Diagnostic { severity: string, message: string, source?: string, action?: string, key?: string, mode?: string }

---@class rex.client.KeymapArgs
---@field actions?        rex.ClientAction[]
---@field server_actions? "all" | "configured" | "none"
---@field defaults?       rex.client.BindingLayer[]
---@field overrides?      rex.client.BindingLayer[]

---@class rex.client.KeymapResult
---@field bindings    rex.client.Binding[]
---@field diagnostics rex.client.Diagnostic[]
---@field actions?    rex.ClientAction[]
---@field modes?      { name: string, exclusive: boolean, blocked?: string[][] } []
---@field config      { path: string, exists: boolean, generation: integer, instance_id: string, hash: string }

---@class rex.ClientAction
---@field name         string
---@field kind?        "client" | "lua" | "block"
---@field title?       string
---@field description? string
---@field category?    string
---@field keywords?    string
---@field args?        table
---@field repeats?     boolean
---@field source?      string

-- Prompts work only inside an action's run function and functions it calls directly.
-- In key-bound functions, rex.on handlers, top-level config, pcall or xpcall,
-- rex.invoke, and library callbacks, both return nil and "failed" without asking.
-- Scripts return nil and "unsupported". In a config action, the first app to answer wins.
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
---@alias rex.Origin "key" | "palette" | "cli" | "api" | "script" | "timer" | "event" | string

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

---@class rex.PluginApi
---@overload fun(plugin: rex.Plugin)
---@field restart fun(name: string): table?, string? Restarts a block plugin that server.status lists.

---@class rex.Plugin
---@field name      string                Lowercase letters, digits, '.', '-', and '_', starting and ending with a letter or digit.
---@field command   string[]              First element must be an absolute executable path, followed by any arguments.
---@field env?      table<string, string>
---@field settings? table
---@field enabled?  boolean

---@class rex.HostConfig
---@field label string
---@field id?   string
---@field icon? string

---@class rex.HostEndpoints: rex.HostConfig
---@field endpoints string[] Addresses tried in order, in any form rex -S accepts, such as studio.tail1234.ts.net or foo://studio through a network plugin.

---@class rex.HostEndpoint: rex.HostConfig
---@field endpoint string

---@alias rex.Host rex.HostEndpoints | rex.HostEndpoint

-- open.handlers.<MIME type> selects a block flavor for opening files.
-- Under resume.trust.<program> and resume.defaults, false removes a rule or flag.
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
---@field flavor   string           For example, com.superlogical.terminal.shell or com.superlogical.fs.browser.
---@field label?   string
---@field options? rex.BlockOptions

---@alias rex.BlockOptions rex.TerminalOptions | rex.FsBrowserOptions | rex.ViewerOptions | table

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
---@field login_path fun(): string?, string?
---@field start      fun(argv: string[], opts?: rex.ExecStartOptions): rex.ProcessHandle?, string?
---@field session    fun(argv: string[], opts?: rex.ExecSessionOptions): rex.ExecSessionResult?, string? Runs on the session's host.

---@class rex.ExecSessionOptions
---@field cwd?         string                        Working directory. Overrides block.
---@field block?       string | { id: string }       Start in this terminal's working directory. For a block handle, pass its id.
---@field env?         table<string, string | false>
---@field interactive? boolean                       Load the shell's interactive startup files.
---@field timeout?     number                        Seconds to wait. Defaults to 10.
---@field max_bytes?   integer                       Maximum number of output bytes to return.

---@class rex.ExecSessionResult
---@field code       integer Exit status, or -1 on a signal or timeout.
---@field ok         boolean
---@field output     string  Terminal output without colors.
---@field timed_out? true
---@field truncated? true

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

-- These paths are local to the process running Lua.
---@class rex.Fs
---@field exists     fun(path: string): boolean
---@field stat       fun(path: string, opts?: { follow?: boolean }): rex.FileStat?, string? follow = false describes a link itself.
---@field list       fun(path: string): rex.FileEntry[]?, string?
---@field realpath   fun(path: string): string?, string?
---@field read       fun(path: string): string?, string?
---@field write      fun(path: string, data: string): true?, string?
---@field mkdir      fun(path: string, opts?: { exclusive?: boolean }): true?, string?      Creates missing parent directories. exclusive fails when path already exists.
---@field remove     fun(path: string): true?, string?                                      Removes a file, a link, or an empty directory. A missing path also returns true.
---@field symlink    fun(target: string, path: string): true?, string?                      Fails when path already exists.
---@field home_dir   fun(): string?, string?
---@field script_dir fun(): string?                                                         Absent for inline scripts.

---@alias rex.FileKind "file" | "directory" | "other"

---@class rex.FileStat
---@field kind       rex.FileKind | "link" "link" only with follow = false.
---@field size       integer               Bytes.
---@field mtime      number                Unix time in seconds.
---@field executable boolean

---@class rex.FileEntry
---@field name  string
---@field kind  rex.FileKind | "link" A broken link has kind "link".
---@field link? boolean

---@class rex.Lock
---@field release fun(self: rex.Lock)

-- Widths are terminal cells.
---@class rex.Text
---@field width         fun(text: string): integer
---@field truncate      fun(text: string, width: integer, suffix?: string): string
---@field truncate_left fun(text: string, width: integer, prefix?: string): string
---@field pad           fun(text: string, width: integer): string
---@field wrap          fun(text: string, width: integer): string[]

---@class rex.Time
---@field now       fun(): number                          Unix time in seconds.
---@field monotonic fun(): number                          Seconds on a monotonic clock.
---@field parse     fun(text: string): number?, string?    Parses an RFC 3339 timestamp.
---@field format    fun(seconds: number): string?, string? Formats Unix time as RFC 3339.

---@class rex.Json
---@field array  fun(values?: table): table                                      Marks a table so an empty array encodes as [].
---@field null   rex.JsonNull                                                    Encodes as null.
---@field encode fun(value: any, opts?: { indent?: boolean }): string?, string?
---@field decode fun(text: string, opts?: { keep_null?: boolean }): any, string? JSON null becomes nil, and a null in an array is dropped. keep_null puts rex.json.null there instead.

---@class rex.JsonNull

-- Samples the running line about once a millisecond. Time spent waiting does not count.
---@class rex.Profile
---@field start     fun(opts?: { interval?: number }) Seconds between samples; defaults to 0.001, at least 0.0001. Raises an error when a profile is already running.
---@field stop      fun(): rex.ProfileResult?         Returns nil when no profile is running.
---@field callbacks fun(): table                      Block plugins only: how often each callback ran and how long it took. Empty elsewhere.

-- print and rex.log show the result as text. Multiply samples by interval for seconds.
---@class rex.ProfileResult
---@field duration  number
---@field interval  number
---@field samples   integer
---@field dropped   integer               Samples without a line, because the profile was full.
---@field lines     rex.ProfileLine[]     Slowest first.
---@field functions rex.ProfileFunction[] Highest self first.

---@class rex.ProfileLine
---@field source  string
---@field line    integer
---@field samples integer

---@class rex.ProfileFunction
---@field name   string
---@field source string
---@field line   integer 0 for code outside any function.
---@field self   integer Samples in the function itself.
---@field total  integer Samples in the function and the functions it called.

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
--- | "block_availability_changed"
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
--- | "session_moved"
--- | "client_joined"
--- | "client_left"
--- | "client_changed"
--- | "keymap_changed"
--- | "hosts_changed"
--- | "plugins_changed"
--- | "network_plugins_changed"
--- | "block_creators_changed"
--- | "tailscale_status_changed"

---@class rex.Event: { [string]: any }
---@field type          string Terminal events have type block_event.
---@field session_id?   string
---@field payload       table  Event-specific fields are also available directly on the event.
---@field block_id?     string
---@field creator_name? string
---@field name?         string Block event name without the creator prefix.

-- Session methods use a block_id handle's session, then the local action or script context.
---@class rex.Session
---@field list                  fun(args?: table): rex.session.ListResult?, string?
---@field create                fun(args?: rex.session.CreateArgs): rex.session.CreateResult?, string?
---@field destroy               fun(args?: rex.session.CloseArgs): table?, string?
---@field move                  fun(args?: { session_id?: string, before_session_id?: string }): table?, string?
---@field transfer_window       fun(args: rex.session.TransferWindowArgs): { revision: integer, to_revision: integer }?, string?
---@field attach_all            fun(args: { event_scope: "session" | "all" }): rex.session.ListResult?, string?
---@field bootstrap             fun(args: rex.session.BootstrapArgs): rex.session.BootstrapResult?, string?
---@field view                  fun(args?: rex.session.Args): rex.SessionView?, string?
---@field list_blocks           fun(args?: rex.session.Args): rex.session.ListBlocksResult?, string?
---@field list_clients          fun(args?: rex.session.Args): rex.session.ListClientsResult?, string?
---@field describe_block        fun(args: rex.session.BlockArgs): rex.session.DescribeBlockResult?, string?
---@field open_items            fun(args: rex.session.OpenItemsArgs): rex.session.OpenItemsResult?, string?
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
---@field [string]              fun(args?: table): table?, string?                                                               Other session methods are forwarded by name.

-- Block calls fill session_id and block_id from the current context.
-- Method parameters go beside the IDs, { block_id = id, data = "hello" },
-- or inside args, { block_id = id, args = { data = "hello" } }.
---@class rex.Block
---@overload fun(): rex.BlockHandle Raises an error when there is no current block.
---@overload fun(target: rex.BlockTarget?, creator?: string | { session?: string, type?: string }): rex.BlockHandle?, string? Resolves the ID or label once. A creator, or type, restricts calls to blocks of that kind. session looks the target up in another session.
---@field call rex.BlockCall

---@alias rex.BlockTarget string | rex.BlockHandle

-- Call methods with a colon. Terminal methods apply to blocks created by com.superlogical.terminal.
---@class rex.BlockHandle
---@field id                     string
---@field session_id             string
---@field close                  fun(self: rex.BlockHandle, args?: { keep_last?: boolean, undoable_for_secs?: integer }): { block_id: string, revision: integer }?, string?
---@field event                  fun(self: rex.BlockHandle, ev: { type: string, [string]: any }): true?, string?
---@field call                   fun(self: rex.BlockHandle, name: string, args?: table): table?, string?
---@field format                 fun(self: rex.BlockHandle, args?: rex.terminal.FormatArgs): rex.terminal.FormatResult?, string?
---@field process                fun(self: rex.BlockHandle, args?: table): rex.terminal.ProcessResult?, string?
---@field pwd                    fun(self: rex.BlockHandle, args?: table): rex.terminal.PwdResult?, string?
---@field title                  fun(self: rex.BlockHandle, args?: table): rex.terminal.TitleResult?, string?
---@field size                   fun(self: rex.BlockHandle, args?: table): rex.terminal.SizeResult?, string?
---@field write                  fun(self: rex.BlockHandle, args: rex.terminal.WriteArgs): rex.terminal.WriteResult?, string?
---@field input                  fun(self: rex.BlockHandle, args: rex.terminal.InputArgs): rex.terminal.WriteResult?, string?
---@field reset                  fun(self: rex.BlockHandle, args?: table): table?, string?
---@field clear                  fun(self: rex.BlockHandle, args?: table): table?, string?
---@field resize                 fun(self: rex.BlockHandle, args: rex.TerminalSize): table?, string?
---@field set_theme              fun(self: rex.BlockHandle, args?: rex.TerminalTheme): table?, string?
---@field program_status         fun(self: rex.BlockHandle, args?: table): rex.terminal.ProgramStatusResult?, string?
---@field program_resume_records fun(self: rex.BlockHandle, args?: table): rex.terminal.ProgramResumeRecordsResult?, string?
---@field list_dir               fun(self: rex.BlockHandle, args?: rex.terminal.ListDirArgs): rex.terminal.ListDirResult?, string?
---@field download_begin         rex.DownloadBegin
---@field upload_begin           rex.UploadBegin
---@field selected               fun(self: rex.BlockHandle, args?: table): rex.fs.SelectedResult?, string?                                                                  File browser only.
---@field shortcuts              fun(self: rex.BlockHandle, args?: table): rex.fs.ShortcutsResult?, string?                                                                 File browser only, like the methods up to toggle_hidden.
---@field filter                 fun(self: rex.BlockHandle, args: { text: string }): table?, string?                                                                        Stays until clear_filter or another folder.
---@field clear_filter           fun(self: rex.BlockHandle, args?: table): table?, string?                                                                                  Fails when there is no filter.
---@field go_to                  fun(self: rex.BlockHandle, args: { path: string }): table?, string?                                                                        Returns before the folder loads, like the other methods that change folder.
---@field go_home                fun(self: rex.BlockHandle, args?: table): table?, string?
---@field go_parent              fun(self: rex.BlockHandle, args?: table): table?, string?
---@field enter_folder           fun(self: rex.BlockHandle, args?: rex.fs.PathArgs): table?, string?
---@field open_entry             fun(self: rex.BlockHandle, args?: rex.fs.PathArgs): table?, string?                                                                        Does what Enter does.
---@field rename                 fun(self: rex.BlockHandle, args: { name: string, path?: string }): table?, string?                                                         Never replaces another item. Returns before the rename finishes.
---@field copy_path              fun(self: rex.BlockHandle, args?: rex.fs.PathArgs): table?, string?
---@field copy_folder_path       fun(self: rex.BlockHandle, args?: table): table?, string?
---@field reload                 fun(self: rex.BlockHandle, args?: table): table?, string?
---@field cancel_read            fun(self: rex.BlockHandle, args?: table): table?, string?                                                                                  Fails when no folder is loading.
---@field select_first           fun(self: rex.BlockHandle, args?: table): table?, string?
---@field select_last            fun(self: rex.BlockHandle, args?: table): table?, string?
---@field select_next            fun(self: rex.BlockHandle, args?: table): table?, string?
---@field select_previous        fun(self: rex.BlockHandle, args?: table): table?, string?
---@field page_down              fun(self: rex.BlockHandle, args?: table): table?, string?
---@field page_up                fun(self: rex.BlockHandle, args?: table): table?, string?
---@field toggle_hidden          fun(self: rex.BlockHandle, args?: table): table?, string?
---@field drag                   fun(self: rex.BlockHandle, args?: rex.fs.DragArgs): rex.fs.DragResult?, string?
---@field open                   fun(self: rex.BlockHandle, args: rex.viewer.OpenArgs): rex.viewer.OpenResult?, string?
---@field drop                   fun(self: rex.BlockHandle, args?: rex.terminal.DropArgs): rex.terminal.DropResult?, string?                                                Fails with code refused when the block declines the items.
---@field input_mode             fun(self: rex.BlockHandle, args?: table): rex.terminal.InputModeResult?, string?
---@field modes                  fun(self: rex.BlockHandle, args?: table): rex.terminal.ModesResult?, string?
---@field ports                  fun(self: rex.BlockHandle, args?: table): rex.terminal.PortsResult?, string?
---@field blob_read              fun(self: rex.BlockHandle, args?: rex.terminal.ReadArgs): rex.terminal.ReadResult?, string?
---@field clipboard_read         fun(self: rex.BlockHandle, args?: rex.terminal.ReadArgs): rex.terminal.ReadResult?, string?
---@field [string]               fun(self: rex.BlockHandle, args?: table): table?, string?                                                                                  Calls a method provided by the creator.

---@class rex.DownloadBegin
---@overload fun(self: rex.BlockHandle, args: rex.terminal.DownloadArgs): rex.terminal.DownloadResult?, string?
---@overload fun(self: rex.BlockHandle, args: rex.fs.DownloadArgs): rex.fs.DownloadResult?, string?

---@class rex.UploadBegin
---@overload fun(self: rex.BlockHandle, args: rex.terminal.UploadArgs): rex.terminal.UploadResult?, string?
---@overload fun(self: rex.BlockHandle, args: rex.fs.UploadArgs): rex.fs.UploadResult?, string?

---@class rex.BlockCall
---@overload fun(creator: "com.superlogical.fs", method: "selected", args?: rex.BlockCallArgs): rex.fs.SelectedResult?, string?
---@overload fun(creator: "com.superlogical.fs", method: "shortcuts", args?: rex.BlockCallArgs): rex.fs.ShortcutsResult?, string?
---@overload fun(creator: "com.superlogical.fs", method: "drag", args?: rex.fs.DragCallArgs | rex.fs.DragCall): rex.fs.DragResult?, string?
---@overload fun(creator: "com.superlogical.fs", method: "download_begin", args: rex.fs.DownloadCallArgs | rex.fs.DownloadCall): rex.fs.DownloadResult?, string?
---@overload fun(creator: "com.superlogical.fs", method: "upload_begin", args: rex.fs.UploadCallArgs | rex.fs.UploadCall): rex.fs.UploadResult?, string?
---@overload fun(creator: "com.superlogical.viewer", method: "open", args: rex.viewer.OpenCallArgs | rex.viewer.OpenCall): rex.viewer.OpenResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "format", args?: rex.terminal.FormatCallArgs | rex.terminal.FormatCall): rex.terminal.FormatResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "process", args?: rex.terminal.CallArgs): rex.terminal.ProcessResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "pwd", args?: rex.terminal.CallArgs): rex.terminal.PwdResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "title", args?: rex.terminal.CallArgs): rex.terminal.TitleResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "size", args?: rex.terminal.CallArgs): rex.terminal.SizeResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "write", args: rex.terminal.WriteCallArgs | rex.terminal.WriteCall): rex.terminal.WriteResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "input", args: rex.terminal.InputCallArgs | rex.terminal.InputCall): rex.terminal.WriteResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "reset", args?: rex.terminal.CallArgs): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "clear", args?: rex.terminal.CallArgs): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "resize", args: rex.terminal.ResizeCallArgs | rex.terminal.ResizeCall): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "set_theme", args?: rex.terminal.SetThemeCallArgs | rex.terminal.SetThemeCall): table?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "program_status", args?: rex.terminal.CallArgs): rex.terminal.ProgramStatusResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "program_resume_records", args?: rex.terminal.CallArgs): rex.terminal.ProgramResumeRecordsResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "list_dir", args?: rex.terminal.ListDirCallArgs | rex.terminal.ListDirCall): rex.terminal.ListDirResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "download_begin", args: rex.terminal.DownloadCallArgs | rex.terminal.DownloadCall): rex.terminal.DownloadResult?, string?
---@overload fun(creator: "com.superlogical.terminal", method: "upload_begin", args: rex.terminal.UploadCallArgs | rex.terminal.UploadCall): rex.terminal.UploadResult?, string?
---@overload fun(creator: "com.superlogical.terminal" | "com.superlogical.fs" | "com.superlogical.viewer", method: "drop", args?: rex.terminal.DropCallArgs | rex.terminal.DropCall): rex.terminal.DropResult?, string?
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
---@overload fun(event: "terminal.bell" | "com.superlogical.terminal.bell", filter?: number | table | (fun(ev: rex.terminal.BellEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.BellEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.child_exited" | "com.superlogical.terminal.child_exited", filter?: number | table | (fun(ev: rex.terminal.ChildExitedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ChildExitedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.clipboard_written" | "com.superlogical.terminal.clipboard_written", filter?: number | table | (fun(ev: rex.terminal.ClipboardWrittenEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ClipboardWrittenEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.desktop_notification" | "com.superlogical.terminal.desktop_notification", filter?: number | table | (fun(ev: rex.terminal.DesktopNotificationEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.DesktopNotificationEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.ports_changed" | "com.superlogical.terminal.ports_changed", filter?: number | table | (fun(ev: rex.terminal.PortsChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.PortsChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.process_changed" | "com.superlogical.terminal.process_changed", filter?: number | table | (fun(ev: rex.terminal.ProcessChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProcessChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_status_changed" | "com.superlogical.terminal.program_status_changed", filter?: number | table | (fun(ev: rex.terminal.ProgramStatusChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramStatusChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_status_removed" | "com.superlogical.terminal.program_status_removed", filter?: number | table | (fun(ev: rex.terminal.ProgramStatusRemovedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramStatusRemovedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.program_resume_changed" | "com.superlogical.terminal.program_resume_changed", filter?: number | table | (fun(ev: rex.terminal.ProgramResumeChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgramResumeChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.progress_report" | "com.superlogical.terminal.progress_report", filter?: number | table | (fun(ev: rex.terminal.ProgressReportEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.ProgressReportEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.pwd_changed" | "com.superlogical.terminal.pwd_changed", filter?: number | table | (fun(ev: rex.terminal.PwdChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.PwdChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.selection_copied" | "com.superlogical.terminal.selection_copied", filter?: number | table | (fun(ev: rex.terminal.SelectionCopiedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.SelectionCopiedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.size_changed" | "com.superlogical.terminal.size_changed", filter?: number | table | (fun(ev: rex.terminal.SizeChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.SizeChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.title_changed" | "com.superlogical.terminal.title_changed", filter?: number | table | (fun(ev: rex.terminal.TitleChangedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.TitleChangedEvent?, rex.Context | "timeout"
---@overload fun(event: "terminal.url_clicked" | "com.superlogical.terminal.url_clicked", filter?: number | table | (fun(ev: rex.terminal.UrlClickedEvent, ctx: rex.Context): boolean), timeout?: number): rex.terminal.UrlClickedEvent?, rex.Context | "timeout"
---@overload fun(event: rex.EventName, filter?: number | table | (fun(ev: rex.Event, ctx: rex.Context): boolean), timeout?: number): rex.Event?, rex.Context | "timeout"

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
---@field host?         string           ID of the hosts.list record the block was created with; absent on this server.
---@field placement     string
---@field window_id?    string
---@field layer_id?     string
---@field owner?        string
---@field availability? rex.Availability
---@field ui?           rex.BlockUi[]
---@field drag?         boolean
---@field drop?         rex.DropKind[]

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
---@field host?         string           ID of the hosts.list record the block was created with; absent on this server.
---@field owner?        string
---@field availability? rex.Availability
---@field ui?           rex.BlockUi[]
---@field drag?         boolean
---@field drop?         rex.DropKind[]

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

---@class rex.FsBrowserOptions
---@field working_dir? string Absolute or starting with ~; it must exist. Defaults to the home directory.

---@class rex.ViewerOptions
---@field path? string Absolute or starting with ~. Omit to wait for an open or drop request.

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
---@field session_ids?        string[]           Included by client.list and client.inspect.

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
---@field program_path?     string   Absolute path a restart runs for command[1]; only on a trusted record whose command starts with a bare name.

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

---@class rex.session.Summary
---@field session_id string
---@field label      string

---@class rex.session.ListResult
---@field sessions rex.session.Summary[]

---@class rex.session.CreateArgs
---@field label?           string
---@field initial_windows? { window_label?: string, layout: rex.Layout } []
---@field idempotency_key? string

---@class rex.session.CreateResult
---@field session_id       string
---@field initial_windows? rex.session.NewWindowResult[]

---@class rex.session.BootstrapArgs
---@field event_scope           "session" | "all"
---@field preferred_session_id? string
---@field attach_session_ids?   string[]
---@field data_tickets?         { creator_name: string, data_ref_id: string, subprotocol?: string } []

---@class rex.session.AttachedSession
---@field session rex.session.Summary
---@field view    rex.SessionView

---@class rex.session.BootstrapResult
---@field client_id          string
---@field server_status      rex.ServerStatus
---@field attach_all         rex.session.ListResult
---@field selected_session?  rex.session.AttachedSession
---@field attached_sessions? rex.session.AttachedSession[]
---@field data_tickets?      { session_id: string, block_id: string, data_ref_id: string, subprotocol?: string, ticket: string, expires_in_ms: integer } []

---@class rex.session.CreationArgs: rex.session.Args
---@field idempotency_key? string Up to 128 bytes. Retrying the same method with this key shortly after success returns the original result.

---@class rex.session.BlockArgs
---@field session_id? string
---@field block_id    rex.BlockTarget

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
---@field block_ids?  rex.BlockTarget[]  Omit or leave empty for every block in the session.
---@field mode?       "take" | "request" take, the default, claims at once; request claims only blocks without an owner.

---@class rex.session.DisownBlockArgs
---@field session_id? string
---@field block_ids?  rex.BlockTarget[] Omit or leave empty for every block in the session.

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

---@class rex.OpenItem
---@field kind  "file" | "directory"
---@field path  string               Absolute path.
---@field name? string
---@field mime? string
---@field size? integer

---@class rex.session.OpenItem: rex.OpenItem
---@field host_id? string Omit for an item on the server.

---@class rex.session.OpenItemsArgs: rex.session.CreationArgs
---@field items      rex.session.OpenItem[] From 1 to 4096 items.
---@field index?     integer                Zero-based initial item. Defaults to 0.
---@field opener?    string                 Block ID. Defaults to the focused block.
---@field with?      string                 Force a specific block flavor.
---@field direction? rex.Direction          Split along the longer side by default.

---@class rex.session.OpenItemsResult: rex.Revision
---@field block_id string
---@field flavor   string
---@field mime     string

---@class rex.session.NewWindowArgs: rex.session.CreationArgs
---@field window_label? string
---@field layout        rex.Layout
---@field focus?        boolean

---@class rex.session.NewWindowResult
---@field window_id? string
---@field block_ids? string[]
---@field revision   integer

---@class rex.session.NewSplitArgs: rex.session.CreationArgs
---@field anchor_id? rex.BlockTarget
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
---@field host?    string           Host ID from hosts.list. Defaults to this server.
---@field flavor   string
---@field options? rex.BlockOptions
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

---@class rex.session.CloseArgs: rex.session.Args
---@field undoable_for_secs? integer Seconds an attached client has to undo the close, up to 600. Zero or omitted closes immediately.

---@class rex.session.CloseWindowArgs: rex.session.CloseArgs
---@field window_id? string

---@class rex.session.MoveBlockArgs
---@field session_id?     string
---@field block_id        rex.BlockTarget
---@field anchor_block_id rex.BlockTarget
---@field direction?      "horizontal" | "vertical"
---@field side?           "before" | "after"
---@field ratio?          number

---@class rex.session.MoveBlockResult
---@field created_split_id? string
---@field removed_split_id? string
---@field revision          integer

---@class rex.session.SwapBlocksArgs
---@field session_id?    string
---@field block_id       rex.BlockTarget
---@field other_block_id rex.BlockTarget

---@class rex.session.FloatBlockArgs
---@field session_id? string
---@field block_id    rex.BlockTarget
---@field bounds      rex.Bounds

---@class rex.session.FloatBlockResult
---@field layer_id? string
---@field revision  integer

---@class rex.session.ZoomBlockArgs
---@field session_id? string
---@field block_id?   rex.BlockTarget
---@field window_id?  string
---@field zoom?       boolean

---@class rex.session.ZoomBlockResult
---@field block_id? string
---@field zoomed    boolean
---@field revision  integer

---@class rex.session.ResizePaneArgs
---@field session_id?     string
---@field direction       "horizontal" | "vertical"
---@field before_block_id rex.BlockTarget
---@field after_block_id  rex.BlockTarget
---@field ratio           number

---@class rex.session.ResizeLayerArgs
---@field session_id? string
---@field layer_id    string
---@field bounds      rex.Bounds

---@class rex.session.MoveWindowArgs
---@field session_id?       string
---@field window_id         string
---@field before_window_id? string

---@class rex.session.TransferWindowArgs: rex.session.MoveWindowArgs
---@field to_session_id string
---@field focus?        boolean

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
---@field block_id    rex.BlockTarget
---@field label?      string

---@class rex.session.AttachResult
---@field client_id string
---@field view      rex.SessionView

---@class rex.BlockCallArgs
---@field session_id? string
---@field block_id?   rex.BlockTarget

---@class rex.fs.SelectedResult
---@field items? rex.fs.SelectedItem[] Absent when nothing is selected.

---@class rex.fs.SelectedItem
---@field kind         "file" | "directory" | "link" | "other"
---@field name         string
---@field path         string                                  Absolute path of the entry, including the link itself for symlinks.
---@field mime?        string
---@field size?        integer
---@field modified_at? string

-- path is absolute, starts with ~, or is relative to the folder on the screen. Defaults to the selected item.
---@class rex.fs.PathArgs
---@field path? string

---@class rex.fs.ShortcutsResult
---@field actions rex.fs.Shortcut[]?

---@class rex.fs.Shortcut
---@field method           string
---@field title            string
---@field args?            table
---@field description?     string
---@field category?        string
---@field keys?            string[] Such as r or ctrl+c. Also listed while a filter or rename prompt takes the keys as text.
---@field checked?         boolean
---@field disabled_reason? string   Set when the action cannot run now.

---@class rex.fs.DragArgs
---@field at? { x: integer, y: integer } Zero-based cell where the drag starts.

---@class rex.fs.DragCallArgs: rex.BlockCallArgs, rex.fs.DragArgs

---@class rex.fs.DragCall: rex.BlockCallArgs
---@field args? rex.fs.DragArgs

---@class rex.fs.DragResult
---@field items? rex.DropItem[]

-- File browser transfers use a tar stream, including for a single file.
---@class rex.fs.DownloadArgs
---@field ref        string   A new UUID prefixed with "download:".
---@field paths      string[] Paths or glob patterns relative to the block's working directory, absolute or starting with ~.
---@field recursive? boolean  Required for directories.

---@class rex.fs.DownloadCallArgs: rex.BlockCallArgs, rex.fs.DownloadArgs

---@class rex.fs.DownloadCall: rex.BlockCallArgs
---@field args rex.fs.DownloadArgs

---@class rex.fs.TransferSize
---@field roots   integer Top-level entries.
---@field entries integer All archive entries, including roots.
---@field size    integer Total file content in bytes.

---@class rex.fs.DownloadResult: rex.fs.TransferSize
---@field ticket        string
---@field expires_in_ms integer

---@class rex.fs.UploadArgs: rex.fs.TransferSize
---@field ref   string A new UUID prefixed with "upload:".
---@field path? string Defaults to the block's working directory.

---@class rex.fs.UploadCallArgs: rex.BlockCallArgs, rex.fs.UploadArgs

---@class rex.fs.UploadCall: rex.BlockCallArgs
---@field args rex.fs.UploadArgs

---@class rex.fs.UploadResult
---@field ticket        string
---@field expires_in_ms integer
---@field path          string

---@class rex.viewer.OpenArgs
---@field items  rex.OpenItem[]
---@field index? integer        Zero-based initial item.

---@class rex.viewer.OpenCallArgs: rex.BlockCallArgs, rex.viewer.OpenArgs

---@class rex.viewer.OpenCall: rex.BlockCallArgs
---@field args rex.viewer.OpenArgs

---@class rex.viewer.OpenResult
---@field declined? boolean True when another block should be tried.

---@class rex.terminal.FormatCall: rex.terminal.CallArgs
---@field args? rex.terminal.FormatArgs

---@class rex.terminal.FormatResult
---@field content string
---@field id?     integer
---@field total?  integer
---@field eof?    boolean

---@class rex.terminal.CallArgs: rex.BlockCallArgs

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

---@class rex.terminal.WriteCall: rex.terminal.CallArgs
---@field args rex.terminal.WriteArgs

---@class rex.terminal.WriteResult
---@field bytes_written integer

---@class rex.terminal.ResizeCall: rex.terminal.CallArgs
---@field args rex.TerminalSize

---@class rex.terminal.ResizeCallArgs: rex.terminal.CallArgs, rex.TerminalSize

---@class rex.terminal.SetThemeCall: rex.terminal.CallArgs
---@field args? rex.TerminalTheme

---@class rex.terminal.SetThemeCallArgs: rex.terminal.CallArgs, rex.TerminalTheme

---@class rex.terminal.ProgramStatusResult
---@field records rex.ProgramStatus[]

---@class rex.terminal.ProgramResumeRecordsResult
---@field records rex.ProgramResumeRecord[] Newest report first; empty when the terminal has none.

---@class rex.terminal.ListDirCall: rex.terminal.CallArgs
---@field args? rex.terminal.ListDirArgs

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

---@class rex.terminal.DropArgs
---@field at?    { x: integer, y: integer } The cell, counted from 0 at the block's top left. Leave out for a drop with no position, such as a paste.
---@field items? rex.DropItem[]

---@class rex.DropItem
---@field kind  "file" | "directory" | "data" Treat other values as data.
---@field name? string                        A file name, never a path.
---@field mime? string
---@field size? integer
---@field path? string                        Only when the target block has the same host_id as the machine that holds the item.
---@field data? string                        Small content, base64 encoded; at most 64 KiB for all the items of one drag.
---@field ref?  string                        A data ref on the source block; never forward it to the target.

---@class rex.terminal.DropResult
---@field send? { item: integer, ref: string } [] Items whose content the block wants, by index in items, and the data ref to send each one to.

---@class rex.terminal.DropCallArgs: rex.terminal.CallArgs, rex.terminal.DropArgs

---@class rex.terminal.DropCall: rex.terminal.CallArgs
---@field args? rex.terminal.DropArgs

---@class rex.terminal.ReadCall: rex.terminal.CallArgs
---@field args? rex.terminal.ReadArgs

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

---@class rex.terminal.ReadCallArgs: rex.terminal.CallArgs, rex.terminal.ReadArgs

---@class rex.terminal.ReadArgs
---@field id?        integer Zero or absent reads the newest result.
---@field offset?    integer Bytes from the start of the result.
---@field max_bytes? integer Defaults to 49152 and is capped at 983040.

---@class rex.terminal.FormatCallArgs: rex.terminal.CallArgs, rex.terminal.FormatArgs

---@class rex.terminal.FormatArgs
---@field format?                 "text" | "html" | "vt"
---@field area?                   rex.terminal.FormatArea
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

---@class rex.terminal.WriteCallArgs: rex.terminal.CallArgs, rex.terminal.WriteArgs

---@class rex.terminal.WriteArgs
---@field data string

---@class rex.terminal.FormatArea
---@field from?      rex.terminal.Position Defaults to the start of scrollback.
---@field to?        rex.terminal.Position Defaults to the last cell of the live screen.
---@field rectangle? boolean               Read a rectangle between the endpoints. Both endpoints are inclusive.

---@alias rex.terminal.Position "cursor" | { tag: "active" | "screen" | "history", x: integer, y: integer }

---@alias rex.terminal.InputPart { text: string } | { paste: string } | { key: string }

---@class rex.terminal.InputCallArgs: rex.terminal.CallArgs, rex.terminal.InputArgs

---@class rex.terminal.InputArgs
---@field parts rex.terminal.InputPart[] Sent together, in order. Each part has exactly one of text, paste, or key.

---@class rex.terminal.InputCall: rex.terminal.CallArgs
---@field args rex.terminal.InputArgs

---@class rex.terminal.ListDirCallArgs: rex.terminal.CallArgs, rex.terminal.ListDirArgs

---@class rex.terminal.ListDirArgs
---@field path?   string
---@field prefix? string
---@field limit?  integer
---@field files?  boolean

---@type rex
rex = {}

-- Rex adds these globals to Lua 5.1.

---@class rex.Bit
---@field band    fun(a: integer, ...: integer): integer
---@field bor     fun(a: integer, ...: integer): integer
---@field bxor    fun(a: integer, ...: integer): integer
---@field bnot    fun(a: integer): integer
---@field lshift  fun(a: integer, n: integer): integer
---@field rshift  fun(a: integer, n: integer): integer
---@field arshift fun(a: integer, n: integer): integer
---@field rol     fun(a: integer, n: integer): integer
---@field ror     fun(a: integer, n: integer): integer
---@field bswap   fun(a: integer): integer
---@field tobit   fun(a: integer): integer
---@field tohex   fun(a: integer, digits?: integer): string Defaults to 8 digits; a negative count gives capitals.

---@type rex.Bit
bit = {}

-- Positions count bytes.
---@class rex.Utf8
---@field charpattern string
---@field char        fun(...: integer): string
---@field len         fun(s: string, i?: integer, j?: integer): integer?, integer?          Returns nil and the position of the first invalid byte.
---@field codepoint   fun(s: string, i?: integer, j?: integer): integer ...
---@field codes       fun(s: string): (fun(s: string, position: integer): integer, integer) , string, integer
---@field offset      fun(s: string, n: integer, i?: integer): integer?

---@type rex.Utf8
utf8 = {}

-- Offsets count from 0. Reads and writes are little-endian, and an offset outside the buffer raises an error.
---@class rex.Buffer
---@operator len: integer
---@field len         fun(self: rex.Buffer): integer
---@field tostring    fun(self: rex.Buffer): string
---@field readu8      fun(self: rex.Buffer, offset: integer): integer
---@field readi8      fun(self: rex.Buffer, offset: integer): integer
---@field readu16     fun(self: rex.Buffer, offset: integer): integer
---@field readi16     fun(self: rex.Buffer, offset: integer): integer
---@field readu32     fun(self: rex.Buffer, offset: integer): integer
---@field readi32     fun(self: rex.Buffer, offset: integer): integer
---@field readf32     fun(self: rex.Buffer, offset: integer): number
---@field readf64     fun(self: rex.Buffer, offset: integer): number
---@field writeu8     fun(self: rex.Buffer, offset: integer, value: integer)
---@field writei8     fun(self: rex.Buffer, offset: integer, value: integer)
---@field writeu16    fun(self: rex.Buffer, offset: integer, value: integer)
---@field writei16    fun(self: rex.Buffer, offset: integer, value: integer)
---@field writeu32    fun(self: rex.Buffer, offset: integer, value: integer)
---@field writei32    fun(self: rex.Buffer, offset: integer, value: integer)
---@field writef32    fun(self: rex.Buffer, offset: integer, value: number)
---@field writef64    fun(self: rex.Buffer, offset: integer, value: number)
---@field readstring  fun(self: rex.Buffer, offset: integer, count: integer): string
---@field writestring fun(self: rex.Buffer, offset: integer, value: string, count?: integer)
---@field fill        fun(self: rex.Buffer, offset: integer, value: integer, count?: integer)
---@field copy        fun(self: rex.Buffer, offset: integer, source: rex.Buffer, from?: integer, count?: integer)
---@field pack        fun(self: rex.Buffer, offset: integer, format: string, ...: any): integer                   Returns the offset after the values.
---@field unpack      fun(self: rex.Buffer, offset: integer, format: string): any ...                             Returns the values, then the offset after them.

---@class rex.BufferLibrary: rex.Buffer
---@field create     fun(size: integer): rex.Buffer
---@field fromstring fun(s: string): rex.Buffer

---@type rex.BufferLibrary
buffer = {}

---@param format string
---@param ...    any
---@return string
function string.pack(format, ...) end

-- Returns the values, then the position after them.
---@param format string
---@param s      string
---@param pos?   integer
---@return any ...
function string.unpack(format, s, pos) end

---@param format string Formats with s or z raise an error.
---@return integer
function string.packsize(format) end

---@param a       table
---@param first   integer
---@param last    integer
---@param to      integer
---@param target? table   Defaults to a.
---@return table target
function table.move(a, first, last, to, target) end

---@param ... any
---@return { n: integer, [integer]: any }
function table.pack(...) end

table.unpack = unpack
