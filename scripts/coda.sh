#!/usr/bin/env bash
# The machine's heavy-run queue, without the PM: a panel takes a turn, the script checks free RAM at that moment.
# Usage:
#   coda.sh prendi <panel> <pesante|locale|giro> <GB>   wait (max CODA_ATTESA s) until free RAM ≥ GB, then take the turn
#   coda.sh lascia <panel>                              release every turn of that panel
#   coda.sh stato                                       who holds what, and the free RAM
# pesante = suites, builds, installs, a push with a suite hook (several at once when RAM allows);
# locale = a container/Supabase stack (one at a time: the volume is shared); giro = a browser walk (one at a time).
# GB comes from the device profile ~/.claude/pm-macchina.md (the PM puts the numbers in its common text).
# Exit 0 taken · 2 not taken after the wait (then: «SERVE» line to the PM) · 1 wrong usage. Test: scripts/test_coda.sh
set -uo pipefail
DIR="${CODA_DIR:-$HOME/.claude/pm-coda}"
ATTESA="${CODA_ATTESA:-1800}"; PASSO="${CODA_PASSO:-30}"; SCADENZA="${CODA_SCADENZA:-10800}"
mkdir -p "$DIR"

free_mb() {
  if [ -n "${CODA_FREE_MB:-}" ]; then echo "$CODA_FREE_MB"; return; fi
  case "$(uname -s)" in
    MINGW*|MSYS*|CYGWIN*)  # integer KB: Windows prints decimals with a comma, so never parse a formatted number
      echo $(( $(powershell -NoProfile -Command "(Get-CimInstance Win32_OperatingSystem).FreePhysicalMemory" | tr -dc '0-9') / 1024 )) ;;
    Darwin)
      vm_stat | awk -v ps="$(sysctl -n hw.pagesize)" '/Pages free/ {f=$3} /Pages inactive/ {i=$3} /Pages speculative/ {s=$4}
        END {gsub(/\./,"",f); gsub(/\./,"",i); gsub(/\./,"",s); printf "%d\n", (f+i+s)*ps/1048576}' ;;
    *) awk '/MemAvailable/ {printf "%d\n", $2/1024}' /proc/meminfo ;;
  esac
}
gb() { awk -v m="$1" 'BEGIN {printf "%.1f", m/1024}'; }
now() { date +%s; }
live() { local t; read -r t _ < "$1" 2>/dev/null || return 1; [ $(( $(now) - t )) -lt "$SCADENZA" ]; }
lock() { local i=0
  until mkdir "$DIR/.lock" 2>/dev/null; do
    i=$((i + 1)); [ $i -gt 60 ] && { rm -rf "$DIR/.lock"; i=0; }   # a lock older than ~60 s was left by a dead run
    sleep 1
  done; }
unlock() { rm -rf "$DIR/.lock"; }

case "${1:-}" in
  prendi)
    name="${2:-}"; tipo="${3:-}"; soglia="${4:-}"
    [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "usage: coda.sh prendi <panel> <pesante|locale|giro> <GB>"; exit 1; }
    case "$tipo" in pesante|locale|giro) ;; *) echo "unknown type «$tipo»: pesante, locale or giro"; exit 1 ;; esac
    [[ "$soglia" =~ ^[0-9]+([.][0-9]+)?$ ]] || { echo "GB must be a number, e.g. 6.5"; exit 1; }
    need=$(awk -v g="$soglia" 'BEGIN {printf "%d", g*1024}')
    fine=$(( $(now) + ATTESA ))
    while :; do
      lock
      motivo=""; f=$(free_mb)
      [ "$f" -ge "$need" ] || motivo="$(gb "$f") GB liberi, ne servono $soglia"
      if [ "$tipo" != pesante ]; then
        for h in "$DIR"/*."$tipo"; do
          [ -e "$h" ] || continue; n="$(basename "$h" ."$tipo")"
          [ "$n" = "$name" ] && continue
          live "$h" && motivo="${motivo:+$motivo; }$tipo già preso da $n"
        done
      fi
      if [ -z "$motivo" ]; then
        echo "$(now) $soglia" > "$DIR/$name.$tipo"; unlock
        echo "PRESO $tipo $name · $(gb "$f") GB liberi · a fine corsa: coda.sh lascia $name"; exit 0
      fi
      unlock
      if [ "$(now)" -ge "$fine" ]; then
        echo "NON PRESO $tipo $name dopo $(( ATTESA / 60 )) min: $motivo. Scrivi al PM una riga SERVE."; exit 2
      fi
      sleep "$PASSO"
    done ;;
  lascia)
    name="${2:-}"; [[ "$name" =~ ^[A-Za-z0-9._-]+$ ]] || { echo "usage: coda.sh lascia <panel>"; exit 1; }
    lock; rm -f "$DIR/$name".*; unlock
    echo "LASCIATO $name · $(gb "$(free_mb)") GB liberi" ;;
  stato)
    for h in "$DIR"/*.*; do
      [ -e "$h" ] || continue
      b="$(basename "$h")"; read -r t g < "$h"; m=$(( ($(now) - t) / 60 ))
      if live "$h"; then echo "${b%.*} ${b##*.} da $m min ($g GB)"
      else echo "${b%.*} ${b##*.} SCADUTO (preso $m min fa): chi l'ha preso fa coda.sh lascia"; fi
    done
    echo "liberi $(gb "$(free_mb)") GB" ;;
  *) sed -n '2,11p' "$0"; exit 1 ;;
esac
