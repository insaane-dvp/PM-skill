#!/usr/bin/env bash
# Free memory on THIS device, local containers, Chrome processes. Read-only.
# Compare the numbers with the thresholds in ~/.claude/pm-macchina.md (the device profile), never with another device's.
set -uo pipefail
case "$(uname -s)" in
  MINGW*|MSYS*|CYGWIN*)
    powershell -NoProfile -Command "\$o=Get-CimInstance Win32_OperatingSystem; '{0:N1} GB free of {1:N1}' -f (\$o.FreePhysicalMemory/1MB), (\$o.TotalVisibleMemorySize/1MB)"
    chrome=$(powershell -NoProfile -Command "@(Get-Process chrome -ErrorAction SilentlyContinue).Count") ;;
  Darwin)
    ps_bytes=$(sysctl -n hw.pagesize)
    vm_stat | awk -v ps="$ps_bytes" -v tot="$(sysctl -n hw.memsize)" '
      /Pages free/ {f=$3} /Pages inactive/ {i=$3} /Pages speculative/ {s=$4}
      END {gsub(/\./,"",f); gsub(/\./,"",i); gsub(/\./,"",s);
           printf "%.1f GB free (free+inactive+speculative) of %.1f\n", (f+i+s)*ps/1073741824, tot/1073741824}'
    chrome=$(pgrep -f "Google Chrome" | wc -l | tr -d ' ') ;;
  *)
    awk '/MemAvailable/ {a=$2} /MemTotal/ {t=$2} END {printf "%.1f GB free of %.1f\n", a/1048576, t/1048576}' /proc/meminfo
    chrome=$(pgrep -f chrome | wc -l | tr -d ' ') ;;
esac
echo "== local containers (each belongs to one panel; ask who before anything else)"
docker ps --format '{{.Names}}  {{.Status}}' 2>/dev/null || echo "docker not running"
echo "chrome processes: ${chrome:-?}"
[ -f "$HOME/.claude/pm-macchina.md" ] || echo "WARNING: no device profile at ~/.claude/pm-macchina.md: copy macchina.template.md and measure"
