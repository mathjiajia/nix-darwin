# Usage: rex-edit [+LINE] [--] FILE...
line=
case ${1-} in
+[0-9]*)
	line=${1#+}
	shift
	;;
esac
if [ "${1-}" = -- ]; then shift; fi

absolute() {
	case $1 in
	/*) printf '%s\n' "$1" ;;
	*) printf '%s\n' "$PWD/$1" ;;
	esac
}

# float_edit fails outside a Rex float.
open_under_float() {
	local files=()
	for file in "$@"; do
		files+=("$(absolute "$file")") # the Neovim under the float may be in another directory
	done
	jq -n '{ files: $ARGS.positional, line: $line }' --argjson line "${line:-null}" --args "${files[@]}" |
		"${REX_BIN_DIR:+$REX_BIN_DIR/}rex" "do" float_edit -b "$REX_BLOCK" --args - >/dev/null 2>&1
}

if [ -n "${REX_BLOCK-}" ] && [ $# -gt 0 ] && open_under_float "$@"; then
	exit 0
fi
exec nvim ${line:+"+$line"} -- "$@"
