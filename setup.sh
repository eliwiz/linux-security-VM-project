#!/bin/bash
#
# setup.sh — one-time installer for the scoring engine. Run once as root on
# the competitor VM:
#
#     sudo ./setup.sh
#
# It installs the sound dependency (sox), seeds /root/score.txt, and adds a
# hidden entry to ROOT's crontab that runs config.sh every minute. Using
# root's crontab (not /etc/cron.d) keeps it out of sight of the black user.

set -u

# --- must be root ----------------------------------------------------------
if [ "$(id -u)" -ne 0 ]; then
	echo "Please run as root:  sudo $0" >&2
	exit 1
fi

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ENGINE="$SCRIPT_DIR/config.sh"
SCORE_FILE="/root/score.txt"

if [ ! -f "$ENGINE" ]; then
	echo "Cannot find config.sh next to setup.sh (looked in $SCRIPT_DIR)" >&2
	exit 1
fi

echo "[*] Installing scoring engine from: $SCRIPT_DIR"

# --- 1. dependencies (sox for the ding/error sounds) -----------------------
install_deps() {
	if command -v play >/dev/null 2>&1; then
		echo "[*] sox already present."
		return 0
	fi
	echo "[*] Installing sox (sound library)..."
	if command -v apt-get >/dev/null 2>&1; then
		apt-get update -y  >/dev/null 2>&1
		apt-get install -y sox libsox-fmt-all alsa-utils >/dev/null 2>&1
	elif command -v dnf >/dev/null 2>&1; then
		dnf install -y sox alsa-utils >/dev/null 2>&1
	elif command -v yum >/dev/null 2>&1; then
		yum install -y sox alsa-utils >/dev/null 2>&1
	else
		echo "[!] No known package manager found — install 'sox' manually for sound." >&2
		return 0
	fi

	if command -v play >/dev/null 2>&1; then
		echo "[*] sox installed."
	else
		echo "[!] sox install did not succeed; the engine will still score, just silently." >&2
	fi
}
install_deps

# --- 1b. make sure cron itself is installed and running --------------------
ensure_cron() {
	if ! command -v crontab >/dev/null 2>&1; then
		echo "[*] Installing cron..."
		if command -v apt-get >/dev/null 2>&1; then
			apt-get install -y cron >/dev/null 2>&1
		elif command -v dnf >/dev/null 2>&1; then
			dnf install -y cronie >/dev/null 2>&1
		elif command -v yum >/dev/null 2>&1; then
			yum install -y cronie >/dev/null 2>&1
		fi
	fi
	# Enable + start the daemon (service name differs by distro).
	if command -v systemctl >/dev/null 2>&1; then
		systemctl enable --now cron    >/dev/null 2>&1 \
			|| systemctl enable --now crond >/dev/null 2>&1
	fi
}
ensure_cron

# --- 2. normalize line endings + make everything executable ----------------
# Strip any stray carriage returns (files edited on Windows) so the shebangs
# work on Linux, then mark the scripts executable.
sed -i 's/\r$//' "$ENGINE" 2>/dev/null
find "$SCRIPT_DIR/lib" -type f -name '*.sh' -exec sed -i 's/\r$//' {} \; 2>/dev/null
chmod +x "$ENGINE" 2>/dev/null
find "$SCRIPT_DIR/lib" -type f -name '*.sh' -exec chmod +x {} \; 2>/dev/null

# --- 3. seed the scoreboard ------------------------------------------------
if [ ! -f "$SCORE_FILE" ]; then
	cat >"$SCORE_FILE" <<-EOF
	TOTAL SCORE: 0
	======================================================================
	Scoring engine installed — first results appear within a minute.
	EOF
fi
chmod 644 "$SCORE_FILE" 2>/dev/null

# --- 4. install the hidden per-minute cron job (root's crontab) ------------
CRON_LINE="* * * * * /bin/bash '$ENGINE' >/dev/null 2>&1"
echo "[*] Installing per-minute cron job in root's crontab..."
( crontab -l 2>/dev/null | grep -vF "$ENGINE" ; echo "$CRON_LINE" ) | crontab -

# --- 5. kick off one run now so the board isn't empty ----------------------
echo "[*] Running the first scoring pass..."
/bin/bash "$ENGINE" >/dev/null 2>&1

echo
echo "[+] Done. The engine runs every minute as root."
echo "    Scoreboard : $SCORE_FILE   (view with: sudo cat $SCORE_FILE)"
echo "    Debug log  : /root/.score_engine.log"
echo "    To remove  : sudo crontab -l | grep -vF '$ENGINE' | sudo crontab -"
