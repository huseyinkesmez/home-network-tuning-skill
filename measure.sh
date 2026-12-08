#!/usr/bin/env bash
# Compare DNS resolvers and run a speed / latency test.
# Usage: ./measure.sh [extra-dns-server ...]
# DNS karşılaştırması ve hız/gecikme testi yapar.

set -u

ROUTER="$(route -n get default 2>/dev/null | awk '/gateway/{print $2}')"
[ -z "$ROUTER" ] && ROUTER="$(ip route 2>/dev/null | awk '/default/{print $3; exit}')"

SERVERS=("$ROUTER" 193.192.98.8 1.1.1.1 8.8.8.8 9.9.9.9 "$@")
DOMAINS=(google.com youtube.com instagram.com wikipedia.org netflix.com)

echo "== DNS lookup time (ms), median of ${#DOMAINS[@]} domains =="
if ! command -v dig >/dev/null 2>&1; then
  echo "dig not found — skipping DNS test (install dnsutils / bind-utils)"
else
  for s in "${SERVERS[@]}"; do
    [ -z "$s" ] && continue
    # Warm the cache once, then measure
    for d in "${DOMAINS[@]}"; do dig @"$s" "$d" +tries=1 +time=2 >/dev/null 2>&1; done
    times=()
    for d in "${DOMAINS[@]}"; do
      t=$(dig @"$s" "$d" +tries=1 +time=2 2>/dev/null | awk '/Query time/{print $4}')
      times+=("${t:-timeout}")
    done
    median=$(printf '%s\n' "${times[@]}" | grep -E '^[0-9]+$' | sort -n | awk '{a[NR]=$1} END{if(NR) print a[int((NR+1)/2)]; else print "n/a"}')
    printf '%-16s %6s ms   (%s)\n' "$s" "$median" "${times[*]}"
  done
  echo "Note: the router and the ISP resolver (193.192.98.8 = Türk Telekom) are listed first;"
  echo "      edit SERVERS in this script for another ISP."
fi

echo
echo "== Ping (20 packets to 1.1.1.1) =="
ping -c 20 1.1.1.1 2>/dev/null | tail -2

echo
echo "== Speed & responsiveness =="
if command -v networkQuality >/dev/null 2>&1; then
  networkQuality -s 2>&1 | sed -n '/SUMMARY/,$p'
else
  echo "networkQuality not available (macOS 12+ only) — use any speed test with a latency-under-load metric."
fi
