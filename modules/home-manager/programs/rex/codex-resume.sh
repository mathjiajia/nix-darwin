# Codex hook: tells Rex how to resume this Codex session.
token=${OSC7577_TOKEN-}
[ -n "$token" ] || exit 0

input=$(cat)
field() { printf '%s' "$input" | /usr/bin/jq -r ".$1 // empty"; }

session_saved() { # Codex saves a new session with its first prompt.
	[ "$(field hook_event_name)" = UserPromptSubmit ] || [ -f "$(field transcript_path)" ]
}

codex_pid() {
	pid=$PPID
	while [ "${pid:-1}" -gt 1 ]; do
		name=$(ps -o comm= -p "$pid")
		if [ "${name##*/}" = codex ]; then
			echo "$pid"
			return
		fi
		pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
	done
	return 1
}

base64_list() {
	list=
	for arg; do
		list=${list:+$list,}$(printf %s "$arg" | base64)
	done
	printf %s "$list"
}

session=$(field session_id)
if [ -z "$session" ] || ! session_saved; then exit 0; fi
pid=$(codex_pid) || exit 0
tty=/dev/$(ps -o tty= -p "$pid" | tr -d ' ')
[ -w "$tty" ] || exit 0

body="pid=$pid:time=$(date +%s):argv=$(base64_list codex resume "$session")"
mac=$(printf '%s:%s' "$body" "$token" | shasum -a 256) # printf is a builtin, so the token stays out of ps
printf '\033]7577;%s:mac=%s\033\134' "$body" "${mac%% *}" >"$tty"
