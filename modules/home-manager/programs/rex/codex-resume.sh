# A Codex hook. Codex doesn't tell Rex how to resume it, so this script reports
# `codex resume SESSION` through OSC 7577. Rex's built-in codex rule trusts it.
token=${OSC7577_TOKEN-}
[ -n "$token" ] || exit 0

input=$(cat)
field() { printf '%s' "$input" | /usr/bin/jq -r ".$1 // empty"; }
session=$(field session_id)
[ -n "$session" ] || exit 0
# Codex saves a new session with its first prompt.
if [ "$(field hook_event_name)" != UserPromptSubmit ] && [ ! -f "$(field transcript_path)" ]; then
	exit 0
fi

pid=$PPID
while [ "${pid:-1}" -gt 1 ]; do
	comm=$(ps -o comm= -p "$pid")
	[ "${comm##*/}" = codex ] && break
	pid=$(ps -o ppid= -p "$pid" | tr -d ' ')
done
[ "${comm##*/}" = codex ] || exit 0
tty=/dev/$(ps -o tty= -p "$pid" | tr -d ' ')
[ -w "$tty" ] || exit 0

argv=
for arg in codex resume "$session"; do
	argv=${argv:+$argv,}$(printf %s "$arg" | base64)
done
body="pid=$pid:time=$(date +%s):argv=$argv"
# printf is a shell builtin, so the token stays out of the process list.
mac=$(printf '%s:%s' "$body" "$token" | shasum -a 256)
printf '\033]7577;%s:mac=%s\033\134' "$body" "${mac%% *}" >"$tty"
