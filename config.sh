#!/bin/bash
#
# config.sh — scoring engine for the linux-security-VM exercise.
#
# Runs every minute from root's crontab (see setup.sh). For every check under
# lib/ it reads the "# POINTS:" line, runs the script, tallies the score, and
# rewrites /root/score.txt. If the total changed since the previous run it
# plays a short chime (points gained) or buzz (points lost) into the desktop
# user's audio session. It prints nothing to any terminal — the competitor is
# not meant to see it running.
#
# Scoring model:
#   * positive POINTS  -> a vulnerability the competitor should fix.
#                         exit 0  => awarded.   exit !=0 => not yet earned.
#   * negative POINTS  -> something required that must stay intact.
#                         exit 0  => fine.      exit !=0 => penalty applied.

set -u

# Cron gives a bare PATH; make sure the tools the checks use are reachable.
export PATH="/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin:${PATH:-}"

# ---------------------------------------------------------------------------
# CONFIGURATION  (safe to tweak)
# ---------------------------------------------------------------------------

# Where this file (and lib/) live. Resolved relative to the script so the whole
# project can sit anywhere in the black user's home.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

LIB_DIR="${LIB_DIR:-$SCRIPT_DIR/lib}"      # folder of check scripts
SCORE_FILE="${SCORE_FILE:-/root/score.txt}" # the scoreboard root owns

# Hidden bookkeeping, kept in root's home so the black user can't peek.
STATE_FILE="${STATE_FILE:-/root/.score_state}"     # last total (for sound diff)
LOG_FILE="${LOG_FILE:-/root/.score_engine.log}"    # rolling debug log

CHECK_TIMEOUT="${CHECK_TIMEOUT:-20}"        # seconds; stops a hung check

# --- sound ------------------------------------------------------------------
SOUND_ENABLED="${SOUND_ENABLED:-1}"         # 0 disables all audio
DESKTOP_USER="${DESKTOP_USER:-black}"       # whose speakers we play into

# ---------------------------------------------------------------------------
# helpers
# ---------------------------------------------------------------------------

log() { printf '%s %s\n' "$(date '+%F %T')" "$*" >>"$LOG_FILE" 2>/dev/null; }

# Parse the signed point value out of a check script's "# POINTS" comment.
# Tolerates the varied styles in lib/ ("# POINTS: 5", "# POINTS : 5", "# POINTS 5").
parse_points() {
	grep -m1 -iE '#[[:space:]]*POINTS' "$1" 2>/dev/null \
		| grep -oE '\-?[0-9]+' | head -n1
}

# Play a tone into the desktop user's PulseAudio/PipeWire session.
#   $1 = ding | error
# Silently no-ops if sound is off, sox isn't installed, or no one is logged in.
play_tone() {
	[ "$SOUND_ENABLED" = "1" ] || return 0
	command -v play >/dev/null 2>&1 || return 0

	local uid runtime
	uid="$(id -u "$DESKTOP_USER" 2>/dev/null)" || return 0
	runtime="/run/user/$uid"
	[ -d "$runtime" ] || return 0            # no active graphical session

	local synth
	if [ "$1" = "ding" ]; then
		synth="synth 0.18 sine 880-1320 gain -6"   # bright rising chime
	else
		synth="synth 0.45 sine 400-120 gain -4"    # low descending buzz
	fi

	sudo -u "$DESKTOP_USER" \
		XDG_RUNTIME_DIR="$runtime" \
		PULSE_SERVER="unix:$runtime/pulse/native" \
		play -q -n $synth >/dev/null 2>&1 &
}

# ---------------------------------------------------------------------------
# scoreboard writer
# ---------------------------------------------------------------------------
# Takes the total, then three newline-separated lists ("pts|name|reason").
write_scoreboard() {
	local total="$1" gains="$2" penalties="$3" pending="$4"
	local tmp="${SCORE_FILE}.tmp.$$"

	{
		printf 'TOTAL SCORE: %s\n' "$total"
		printf '%s\n' "======================================================================"
		printf 'Scored exercise — updated %s\n\n' "$(date '+%F %T')"

		printf 'POINTS EARNED\n'
		printf '%s\n' "----------------------------------------------------------------------"
		if [ -n "$gains" ]; then
			while IFS='|' read -r pts name reason; do
				[ -z "$name" ] && continue
				printf '  [%+d]  %-28s %s\n' "$pts" "$name" "$reason"
			done <<<"$gains"
		else
			printf '  (nothing yet)\n'
		fi

		printf '\nPOINTS LOST (penalties)\n'
		printf '%s\n' "----------------------------------------------------------------------"
		if [ -n "$penalties" ]; then
			while IFS='|' read -r pts name reason; do
				[ -z "$name" ] && continue
				printf '  [%+d]  %-28s %s\n' "$pts" "$name" "$reason"
			done <<<"$penalties"
		else
			printf '  (none — nice work)\n'
		fi
	} >"$tmp" 2>/dev/null

	mv -f "$tmp" "$SCORE_FILE" 2>/dev/null
	chmod 644 "$SCORE_FILE" 2>/dev/null
}

# ---------------------------------------------------------------------------
# main
# ---------------------------------------------------------------------------
main() {
	mkdir -p "$(dirname "$SCORE_FILE")" 2>/dev/null

	if [ ! -d "$LIB_DIR" ]; then
		log "lib dir not found: $LIB_DIR"
		exit 1
	fi

	local total=0
	local gains="" penalties="" pending=""
	local script pts name output rc

	while IFS= read -r script; do
		pts="$(parse_points "$script")"
		[ -z "$pts" ] && continue           # no POINTS comment -> not a check

		name="$(basename "$script" .sh)"
		output="$(timeout "$CHECK_TIMEOUT" bash "$script" 2>&1)"
		rc=$?
		# Squash multi-line output into one tidy reason string.
		output="$(printf '%s' "$output" | tr '\n' ' ' | tr -s ' ' | sed 's/^ //; s/ $//')"

		if [ "$pts" -ge 0 ]; then
			if [ "$rc" -eq 0 ]; then
				total=$(( total + pts ))
				gains+="${pts}|${name}|${output}"$'\n'
			else
				pending+="${pts}|${name}|${output}"$'\n'
			fi
		else
			if [ "$rc" -ne 0 ]; then         # requirement violated
				total=$(( total + pts ))     # pts is negative
				penalties+="${pts}|${name}|${output}"$'\n'
			fi
		fi
	done < <(find "$LIB_DIR" -type f -name '*.sh' 2>/dev/null | sort)

	write_scoreboard "$total" "$gains" "$penalties" "$pending"

	# --- sound on change ---------------------------------------------------
	local prev=""
	[ -f "$STATE_FILE" ] && prev="$(cat "$STATE_FILE" 2>/dev/null)"
	if [ -n "$prev" ] && [ "$total" != "$prev" ]; then
		if [ "$total" -gt "$prev" ]; then
			play_tone ding
		else
			play_tone error
		fi
	fi
	printf '%s' "$total" >"$STATE_FILE" 2>/dev/null

	log "total=$total (prev=${prev:-none})"

	# Keep the debug log from growing forever.
	if [ -f "$LOG_FILE" ]; then
		tail -n 500 "$LOG_FILE" >"${LOG_FILE}.tmp" 2>/dev/null && \
			mv -f "${LOG_FILE}.tmp" "$LOG_FILE" 2>/dev/null
	fi
}

main "$@"
