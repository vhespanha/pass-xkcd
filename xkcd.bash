#!/usr/bin/env bash
# pass-xkcd - A pass extension to generate xkcd-style passphrases

set -euo pipefail

readonly VERSION="0.1.0"

# defaults
LENGTH=4
SEPARATOR=" "
QUIET=0
FORCE=0

PREFIX="${PASSWORD_STORE_DIR:-$HOME/.password-store}"

die() {
	echo "$@" >&2
	exit 1
}

check_sneaky_paths() {
	local path
	for path in "$@"; do
		[[ $path =~ /\.\.$ || $path =~ ^\.\./ || $path =~ /\.\./ || $path =~ ^\.\.$ ]] && die "Error: You've attempted to pass a sneaky path to pass. Go home."
	done
}

join_by() {
	# join_by <sep> <item1> <item2> ...
	local sep=$1
	shift
	printf '%s' "$1"
	shift
	for item in "$@"; do
		printf '%s%s' "$sep" "$item"
	done
}

_yesno() {
	# _yesno "Prompt..."
	[[ -t 0 ]] || return 0   # non-interactive -> treat as "yes"
	local prompt="$1"
	local reply
	while true; do
		read -r -p "$prompt [y/N] " reply
		case "$reply" in
			[yY]) return 0 ;;
			[nN]|"") return 1 ;;  # default No
			*) printf 'Please answer y or n.\n' ;;
		esac
	done
}

cmd_xkcd_version() {
	cat <<-_EOF
		$PROGRAM $COMMAND $VERSION - A pass extension to generate xkcd-style passphrases
	_EOF
}

cmd_xkcd_usage() {
	cmd_xkcd_version
	echo
	cat <<-_EOF
	Usage:
		$PROGRAM $COMMAND [-h|--help] [-v|--version] [-l|--length <n>] [-s|--separator <s>] [-q|--quiet] [-f|--force] pass-name

	Options:
		-l, --length <n>        Number of words in the passphrase (1-10, default: 4).
		-s, --separator <s>     Separator string between words (default: " ").
		-f, --force             Don't prompt before overwriting an existing password.
		-q, --quiet             Don't ask for confirmation before inserting the phrase.
		-h, --help              Show this help message and exit.
		-v, --version           Show version information.

	More information may be found in the pass-xkcd(1) man page.
	_EOF
}

_insert() {
	# _insert <phrase> <pass-name> [...]
	local phrase="$1"; shift
	# feed pass insert with the passphrase twice for confirmation
	printf '%s\n%s\n' "$phrase" "$phrase" | pass insert -e "$@"
}

cmd_xkcd() {
	local pass_name="$@"

	# check if we're overwriting a password
	if [[ $FORCE -eq 0 && -e "$PREFIX/$pass_name.gpg" ]]; then
		if ! _yesno "An entry already exists for $pass_name. Overwrite it?"; then
			exit 1
		fi
	fi

	local DICT="/usr/share/dict/words"
	local tmpfile
	tmpfile="$(mktemp 2>/dev/null)" || tmpfile="/tmp/pass-xkcd.$RANDOM.$$"
	trap 'rm -f "${tmpfile:-}"' EXIT

	if [[ ! -r "$DICT" ]]; then
		printf '%s\n' "Dictionary not found or unreadable: $DICT" >&2
		return 1
	fi

	# build a filtered dictionary: words 4–8 chars, lowercase a-z only
	awk 'length($0) >= 4 && length($0) <= 8 && $0 ~ /^[a-z]+$/' "$DICT" > "$tmpfile"

	local count
	count=$(wc -l < "$tmpfile")
	# sanitize wc output just in case
	count=${count//[^0-9]/}
	if (( count == 0 )); then
		printf '%s\n' "No candidate words found in filtered dictionary." >&2
		return 1
	fi

	# helper to pick a random word
	pick_word() {
		local r
		r=$(od -An -N4 -tu4 /dev/urandom | tr -d ' ')
		r=$((10#$r))   # force decimal interpretation
		local n=$(( (r % count) + 1 ))
		sed -n "${n}p" "$tmpfile"
	}

	# generate until accepted
	local phrase words i word
	while :; do
		words=()
		for (( i=0; i<LENGTH; i++ )); do
			word="$(pick_word)"
			words+=("$word")
		done

		# support multi-character separators with join_by
		phrase="$(join_by "$SEPARATOR" "${words[@]}")"

		if [[ ${QUIET:-0} -eq 0 ]]; then
			printf '\033[1mThe generated passphrase for \033[4m%s\033[24m is:\033[0m\n\033[1m\033[93m%s\033[0m\n' "$*" "$phrase"
			if _yesno "Are you sure you want to proceed with this passphrase?"; then
				break
			fi
			# otherwise generate again
		else
			break
		fi
	done

	_insert "$phrase" "$pass_name"
}

GETOPT=${GETOPT:-getopt}

small_arg="hvqfl:s:"
long_arg="help,version,quiet,force,length:,separator:"

if ! opts="$($GETOPT -o "$small_arg" -l "$long_arg" -n "$PROGRAM $COMMAND" -- "$@")"; then
	cmd_xkcd_usage
	exit 1
fi
eval set -- "$opts"

while true; do
	case "$1" in
		-l|--length)
			LENGTH="$2"
			shift 2
			;;
		-s|--separator)
			SEPARATOR="$2"
			shift 2
			;;
		-q|--quiet)
			QUIET=1
			shift
			;;
		-f|--force)
			FORCE=1
			shift
			;;
		-h|--help)
			cmd_xkcd_usage
			exit 0
			;;
		-v|--version)
			cmd_xkcd_version
			exit 0
			;;
		--)
			shift
			break
			;;
	esac
done

# validate LENGTH
if ! [[ "$LENGTH" =~ ^[0-9]+$ ]]; then
	printf '%s\n' "Invalid length: $LENGTH" >&2
	exit 1
fi
if (( LENGTH < 1 || LENGTH > 10 )); then
	printf '%s\n' "Length must be between 1 and 10." >&2
	exit 1
fi

# remaining args: pass-name (required)
if (( $# < 1 )); then
	printf '%s\n' "No pass-name supplied." >&2
	cmd_xkcd_usage
	exit 1
fi

cmd_xkcd "$@"
