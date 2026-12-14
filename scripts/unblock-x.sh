#!/usr/bin/env bash
# unblock-x.sh - Remove X.com / Twitter blocks from the hosts file and flush DNS.
# Works on macOS and Linux. Run with: sudo ./unblock-x.sh
set -euo pipefail

HOSTS_FILE="/etc/hosts"
DOMAINS=(
  x.com www.x.com api.x.com mobile.x.com
  twitter.com www.twitter.com mobile.twitter.com api.twitter.com
  t.co twimg.com abs.twimg.com pbs.twimg.com video.twimg.com
)

if [[ $EUID -ne 0 ]]; then
  echo "This script needs admin rights. Re-run with: sudo $0" >&2
  exit 1
fi

backup="${HOSTS_FILE}.bak.$(date +%Y%m%d%H%M%S)"
cp "$HOSTS_FILE" "$backup"
echo "Backed up $HOSTS_FILE to $backup"

# On macOS a blocker may have locked the file; clear the immutable flag if set.
if [[ "$(uname)" == "Darwin" ]]; then
  chflags nouchg,noschg "$HOSTS_FILE" 2>/dev/null || true
else
  command -v chattr >/dev/null && chattr -i "$HOSTS_FILE" 2>/dev/null || true
fi

domain_list="${DOMAINS[*]}"
tmp="$(mktemp)"
# Drop any non-comment line that maps one of the listed hostnames.
awk -v list="$domain_list" '
  BEGIN { n = split(list, d, " "); for (i = 1; i <= n; i++) block[tolower(d[i])] = 1 }
  /^[[:space:]]*#/ || NF < 2 { print; next }
  {
    line = $0; sub(/#.*/, "", line); split(line, f, /[[:space:]]+/)
    for (i in f) if (f[i] != "" && tolower(f[i]) in block) { removed++; next_line = 1 }
    if (next_line) { next_line = 0; print "Removed: " $0 > "/dev/stderr"; next }
    print
  }
  END { if (!removed) print "No X/Twitter entries found in hosts file." > "/dev/stderr" }
' "$HOSTS_FILE" > "$tmp"

cat "$tmp" > "$HOSTS_FILE"   # write in place to keep owner and permissions
rm -f "$tmp"

echo "Flushing DNS cache..."
case "$(uname)" in
  Darwin)
    dscacheutil -flushcache
    killall -HUP mDNSResponder 2>/dev/null || true
    ;;
  Linux)
    if command -v resolvectl >/dev/null; then resolvectl flush-caches || true
    elif command -v systemd-resolve >/dev/null; then systemd-resolve --flush-caches || true
    fi
    command -v nscd >/dev/null && nscd -i hosts 2>/dev/null || true
    ;;
esac

echo "Done. Restart your browser (or clear its DNS cache at chrome://net-internals/#dns)."
